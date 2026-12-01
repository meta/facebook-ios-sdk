/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Foundation

/// Dedupes manually logged IAP events against the implicitly logged (auto-logged) copies of the same purchase.
///
/// Events are logged as soon as they are processed rather than held for the dedupe window. Each logged event is
/// kept for the length of the dedupe window, including across backgrounding and relaunch, so a twin that arrives
/// later can still be paired with it. The copy
/// that arrives second is tagged as the duplicate. Before a manual event is logged, new StoreKit 2 transactions are
/// observed first so that, when possible, the implicit copy is logged ahead of it and remains the surviving copy.
final class IAPDedupeProcessor: _IAPDedupeProcessing {
  private(set) var isEnabled = false
  private var recentManualEvents: [DedupableEvent] = []
  private var recentImplicitEvents: [DedupableEvent] = []
  private var manualEventsAwaitingTransactions: [UUID: DedupableEvent] = [:]
  private var followUpObservationTasks: [UUID: Task<Void, Never>] = [:]

  private static let dateFormatter = DateFormatter()
  private static var valueToSumKey = "_valueToSum"
  static var configuredDependencies: TypeDependencies?
  static var defaultDependencies: TypeDependencies? = .init(
    appEventsConfigurationProvider: _AppEventsConfigurationManager.shared,
    dataStore: UserDefaults.standard,
    eventLogger: AppEvents.shared,
    transactionObserver: IAPTransactionObserver.shared
  )

  private static var dedupWindow: TimeInterval {
    guard let dependencies = try? Self.getDependencies() else {
      return IAPConstants.defaultIAPDedupeWindow
    }
    let configuredWindow =
      dependencies.appEventsConfigurationProvider.cachedAppEventsConfiguration.iapManualAndAutoLogDedupWindow
    return TimeInterval(configuredWindow / 1000)
  }

  static let shared = IAPDedupeProcessor()

  private init() {
    Self.dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
    Self.dateFormatter.dateFormat = IAPConstants.transactionDateFormat
  }
}

// MARK: - DependentAsObject

extension IAPDedupeProcessor: DependentAsType {
  struct TypeDependencies {
    var appEventsConfigurationProvider: _AppEventsConfigurationProviding
    var dataStore: DataPersisting
    var eventLogger: EventLogging
    var transactionObserver: IAPNewTransactionObserving
  }
}

// MARK: - Public APIs

extension IAPDedupeProcessor {
  func enable() {
    guard !isEnabled else {
      return
    }
    synchronized(self) {
      isEnabled = true
    }
  }

  func disable() {
    var tasksToCancel: [Task<Void, Never>] = []
    synchronized(self) {
      isEnabled = false
      tasksToCancel = Array(followUpObservationTasks.values)
      followUpObservationTasks = [:]
    }
    // Pending follow-ups would otherwise outlive the dedupe state they read.
    tasksToCancel.forEach { $0.cancel() }
  }

  /// Persists manual events that are still waiting on new transactions, so they are not lost if the app is
  /// terminated in the background. Their pending tasks will not log them; `processSavedEvents()` will.
  /// Logged events that can still pair are persisted too, so a twin processed after a relaunch can pair with them.
  func saveNonProcessedEvents() {
    guard let dependencies = try? Self.getDependencies() else {
      return
    }
    // The saved events are read and written under the same lock as processSavedEvents(), so neither loses the
    // other's events.
    synchronized(self) {
      persistRecentEvents(to: dependencies.dataStore)
      let pendingEvents = Array(manualEventsAwaitingTransactions.values)
      manualEventsAwaitingTransactions = [:]
      guard !pendingEvents.isEmpty else {
        return
      }
      // Keep any saved events that have not been processed yet, rather than overwriting them.
      let manualEvents = Self.savedEvents(forKey: IAPConstants.manuallyLoggedDedupableEventsKey) + pendingEvents
      Self.save(manualEvents, forKey: IAPConstants.manuallyLoggedDedupableEventsKey, to: dependencies.dataStore)
    }
  }

  /// Dedupes and logs saved events right away, like newly processed events. This includes events saved by
  /// earlier SDK versions, which held both manual and implicit events for the dedupe window and persisted the
  /// unsent ones.
  func processSavedEvents() {
    guard let dependencies = try? Self.getDependencies() else {
      return
    }
    var manualEvents: [DedupableEvent] = []
    var implicitEvents: [DedupableEvent] = []
    synchronized(self) {
      restoreRecentEvents(from: dependencies.dataStore)
      manualEvents = Self.savedEvents(forKey: IAPConstants.manuallyLoggedDedupableEventsKey)
      implicitEvents = Self.savedEvents(forKey: IAPConstants.implicitlyLoggedDedupableEventsKey)
      dependencies.dataStore.fb_removeObject(forKey: IAPConstants.manuallyLoggedDedupableEventsKey)
      dependencies.dataStore.fb_removeObject(forKey: IAPConstants.implicitlyLoggedDedupableEventsKey)
      guard !implicitEvents.isEmpty || !manualEvents.isEmpty else {
        return
      }
      removeExpiredRecentEvents()
      // Saved implicit events pair with manual events already logged, so they are the later copy.
      for index in implicitEvents.indices {
        implicitEvents[index] = Self.dedupe(implicitEvents[index], againstLoggedTwins: &recentManualEvents)
      }
      // Saved manual events pair with implicit events already logged or saved alongside them.
      var implicitTwins = recentImplicitEvents + implicitEvents
      for index in manualEvents.indices {
        manualEvents[index] = Self.dedupe(manualEvents[index], againstLoggedTwins: &implicitTwins)
      }
      recentImplicitEvents = implicitTwins
      recentManualEvents.append(contentsOf: manualEvents)
    }
    guard !implicitEvents.isEmpty || !manualEvents.isEmpty else {
      return
    }
    Self.log(implicitEvents + manualEvents)
    if manualEvents.contains(where: { !$0.hasBeenProdDeduped }) {
      scheduleFollowUpObservations(using: dependencies.transactionObserver)
    }
  }

  func shouldDedupeEvent(
    _ eventName: AppEvents.Name,
    valueToSum: NSNumber?,
    parameters: [AppEvents.ParameterName: Any]?
  ) -> Bool {
    guard IAPConstants.dedupableEvents.contains(eventName) else {
      return false
    }
    guard let dependencies = try? Self.getDependencies() else {
      return false
    }
    guard let parameters = parameters?.stringKeys.keys else {
      return false
    }
    let productionDedupConfig =
      dependencies.appEventsConfigurationProvider.cachedAppEventsConfiguration.iapProdDedupConfiguration
    let testDedupConfig =
      dependencies.appEventsConfigurationProvider.cachedAppEventsConfiguration.iapTestDedupConfiguration
    let valueParameters = Set(productionDedupConfig[Self.valueToSumKey] ?? [Self.valueToSumKey])
    let currencyKey = AppEvents.ParameterName.currency.rawValue
    let currencyParameters = Set(productionDedupConfig[currencyKey] ?? [currencyKey])
    let iapParameters = Set(
      productionDedupConfig.filter { $0.key != Self.valueToSumKey && $0.key != currencyKey }.values.flatMap { $0 } +
        testDedupConfig.values.flatMap { $0 }
    )
    let valueCheck = valueToSum != nil || !valueParameters.isDisjoint(with: parameters)
    return valueCheck && !currencyParameters.isDisjoint(with: parameters) && !iapParameters.isDisjoint(with: parameters)
  }

  func processManualEvent(
    _ eventName: AppEvents.Name,
    valueToSum: NSNumber?,
    parameters: [AppEvents.ParameterName: Any]?,
    accessToken: AccessToken?,
    operationalParameters: [AppOperationalDataType: [String: Any]]?
  ) {
    var manualParams = parameters
    if manualParams == nil {
      manualParams = [
        AppEvents.ParameterName.logTime: Int(_AppEventsUtility.shared.unixTimeNow),
      ]
    } else {
      if let keys = manualParams?.keys, !keys.contains(AppEvents.ParameterName.logTime) {
        manualParams?[AppEvents.ParameterName.logTime] = Int(_AppEventsUtility.shared.unixTimeNow)
      }
    }
    let event = DedupableEvent(
      eventName: eventName,
      valueToSum: valueToSum,
      parameters: manualParams?.stringKeys,
      isImplicitEvent: false,
      accessToken: accessToken,
      operationalParameters: operationalParameters?.stringKeys
    )
    let eventID = UUID()
    synchronized(self) {
      manualEventsAwaitingTransactions[eventID] = event
    }
    let transactionObserver = (try? Self.getDependencies())?.transactionObserver
    Task {
      // Observe new transactions first so that a matching implicit event is logged before this one.
      await transactionObserver?.observeNewTransactions()
      self.logManualEventAwaitingTransactions(eventID, transactionObserver: transactionObserver)
    }
  }

  func processImplicitEvent(
    _ eventName: AppEvents.Name,
    valueToSum: NSNumber?,
    parameters: [AppEvents.ParameterName: Any]?,
    accessToken: AccessToken?,
    operationalParameters: [AppOperationalDataType: [String: Any]]?
  ) {
    var event = DedupableEvent(
      eventName: eventName,
      valueToSum: valueToSum,
      parameters: parameters?.stringKeys,
      isImplicitEvent: true,
      accessToken: accessToken,
      operationalParameters: operationalParameters?.stringKeys
    )
    synchronized(self) {
      removeExpiredRecentEvents()
      event = Self.dedupe(event, againstLoggedTwins: &recentManualEvents)
      recentImplicitEvents.append(event)
    }
    Self.log([event])
  }

  class func areDuplicates(
    implicitEvent: DedupableEvent,
    manualEvent: DedupableEvent,
    dedupConfiguration: [String: [String]]
  ) -> String? {
    guard implicitEvent.eventName == manualEvent.eventName,
          areWithinDedupWindow(implicitEvent: implicitEvent, manualEvent: manualEvent),
          valueCheck(implicitEvent: implicitEvent, manualEvent: manualEvent, dedupConfiguration: dedupConfiguration),
          currencyCheck(implicitEvent: implicitEvent, manualEvent: manualEvent, dedupConfiguration: dedupConfiguration)
    else {
      return nil
    }
    guard let dedupKey = iapKeyCheck(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: dedupConfiguration
    ) else {
      return nil
    }
    return dedupKey
  }
}

// MARK: - Private Methods

extension IAPDedupeProcessor {
  private func logManualEventAwaitingTransactions(
    _ eventID: UUID,
    transactionObserver: IAPNewTransactionObserving?
  ) {
    var eventToLog: DedupableEvent?
    synchronized(self) {
      // The event is gone if it was persisted on backgrounding; processSavedEvents() logs it instead.
      guard var event = manualEventsAwaitingTransactions.removeValue(forKey: eventID) else {
        return
      }
      removeExpiredRecentEvents()
      event = Self.dedupe(event, againstLoggedTwins: &recentImplicitEvents)
      recentManualEvents.append(event)
      eventToLog = event
    }
    guard let eventToLog else {
      return
    }
    Self.log([eventToLog])
    if !eventToLog.hasBeenProdDeduped {
      scheduleFollowUpObservations(using: transactionObserver)
    }
  }

  /// Observes new transactions again while an untagged manual event can still pair with its implicit twin.
  /// StoreKit can report a transaction as unfinished for a moment after it is finished, and apps often log the
  /// purchase before finishing it, so the twin may not be found by the observation made before logging. The first
  /// follow-up comes soon after logging; the second comes at the end of the dedupe window, when the SDK used to
  /// observe before deduping held events.
  private func scheduleFollowUpObservations(using transactionObserver: IAPNewTransactionObserving?) {
    guard let transactionObserver else {
      return
    }
    let window = Self.dedupWindow
    let delays = [min(IAPConstants.iapDedupeFollowUpObservationDelay, window / 2), window]
    let taskID = UUID()
    // Registered under the lock so the task cannot finish and unregister before it is registered, and so a
    // disable() that has already cancelled the pending tasks cannot miss this one.
    synchronized(self) {
      guard isEnabled else {
        return
      }
      followUpObservationTasks[taskID] = Task {
        defer { self.finishFollowUpObservations(taskID) }
        var elapsed: TimeInterval = 0
        for delay in delays where delay > elapsed {
          try? await Task.sleep(nanoseconds: UInt64((delay - elapsed) * 1_000_000_000))
          elapsed = delay
          guard !Task.isCancelled, self.shouldObserveAgain() else {
            return
          }
          await transactionObserver.observeNewTransactions()
        }
      }
    }
  }

  private func finishFollowUpObservations(_ taskID: UUID) {
    synchronized(self) {
      followUpObservationTasks[taskID] = nil
    }
  }

  private func shouldObserveAgain() -> Bool {
    var shouldObserve = false
    synchronized(self) {
      guard isEnabled else {
        return
      }
      removeExpiredRecentEvents()
      shouldObserve = recentManualEvents.contains { !$0.hasBeenProdDeduped }
    }
    return shouldObserve
  }

  /// Drops logged events that can no longer pair with a new event because they are outside the dedupe window.
  /// Events are kept for twice the window, because the follow-up observation at the end of the window can queue
  /// behind other observations before it finds a twin. Pairing itself still requires the two events to be within
  /// the window.
  ///
  /// A manual event that has not paired is kept for longer. Its implicit twin is timed by its transaction, not by
  /// when it is observed, so it can still pair when StoreKit only reports the transaction later, such as after a
  /// relaunch. A late manual twin cannot pair, because a manual event is timed when it is logged.
  private func removeExpiredRecentEvents() {
    let now = TimeInterval(_AppEventsUtility.shared.unixTimeNow)
    let retention = Self.dedupWindow * 2
    let isUnexpired = { (event: DedupableEvent, retention: TimeInterval) -> Bool in
      guard let eventTime = Self.eventTime(of: event) else {
        return false
      }
      return eventTime >= now - retention
    }
    recentManualEvents = recentManualEvents.filter { event in
      isUnexpired(
        event,
        event.hasBeenProdDeduped ? retention : max(retention, IAPConstants.iapDedupeUnpairedManualEventRetention)
      )
    }
    recentImplicitEvents = recentImplicitEvents.filter { isUnexpired($0, retention) }
  }

  /// Moves logged events that can still pair into storage, so that a twin processed after the app is terminated in
  /// the background still pairs with them. `processSavedEvents()` restores them. Called under the lock.
  private func persistRecentEvents(to dataStore: DataPersisting) {
    removeExpiredRecentEvents()
    let canStillPair = { (event: DedupableEvent) in !event.hasBeenProdDeduped || !event.hasBeenTestDeduped }
    // Keep any persisted events that have not been restored yet, rather than overwriting them.
    let manualEvents = Self.savedEvents(forKey: IAPConstants.recentManualDedupableEventsKey)
      + recentManualEvents.filter(canStillPair)
    let implicitEvents = Self.savedEvents(forKey: IAPConstants.recentImplicitDedupableEventsKey)
      + recentImplicitEvents.filter(canStillPair)
    recentManualEvents = []
    recentImplicitEvents = []
    Self.save(manualEvents, forKey: IAPConstants.recentManualDedupableEventsKey, to: dataStore)
    Self.save(implicitEvents, forKey: IAPConstants.recentImplicitDedupableEventsKey, to: dataStore)
  }

  /// Restores the logged events persisted by `persistRecentEvents(to:)`. They are not logged again. Called under the
  /// lock.
  private func restoreRecentEvents(from dataStore: DataPersisting) {
    recentManualEvents = Self.savedEvents(forKey: IAPConstants.recentManualDedupableEventsKey) + recentManualEvents
    recentImplicitEvents = Self.savedEvents(forKey: IAPConstants.recentImplicitDedupableEventsKey)
      + recentImplicitEvents
    dataStore.fb_removeObject(forKey: IAPConstants.recentManualDedupableEventsKey)
    dataStore.fb_removeObject(forKey: IAPConstants.recentImplicitDedupableEventsKey)
    removeExpiredRecentEvents()
  }

  /// Pairs a new event with the first matching logged twin and tags the new event as the duplicate. A twin that
  /// has already been paired is skipped, so each event pairs at most once under each dedupe configuration.
  private class func dedupe(
    _ event: DedupableEvent,
    againstLoggedTwins loggedTwins: inout [DedupableEvent]
  ) -> DedupableEvent {
    guard let dependencies = try? getDependencies() else {
      return event
    }
    let configuration = dependencies.appEventsConfigurationProvider.cachedAppEventsConfiguration
    let productionDedupConfig = configuration.iapProdDedupConfiguration
    let testDedupConfig = configuration.iapTestDedupConfiguration
    var result = event
    for (index, twin) in loggedTwins.enumerated() where !result.hasBeenProdDeduped && !twin.hasBeenProdDeduped {
      guard let key = dedupKey(between: result, and: twin, dedupConfiguration: productionDedupConfig) else {
        continue
      }
      result = injectDedupeParameters(
        nonDedupedEvent: twin,
        dedupedEvent: result,
        prodDedupeKey: key,
        shouldOverrideNonDedupedEventTime: true
      )
      result.hasBeenProdDeduped = true
      loggedTwins[index].hasBeenProdDeduped = true
    }
    for (index, twin) in loggedTwins.enumerated() where !result.hasBeenTestDeduped && !twin.hasBeenTestDeduped {
      guard let key = dedupKey(between: result, and: twin, dedupConfiguration: testDedupConfig) else {
        continue
      }
      result = injectDedupeParameters(nonDedupedEvent: twin, dedupedEvent: result, testDedupKey: key)
      result.hasBeenTestDeduped = true
      loggedTwins[index].hasBeenTestDeduped = true
    }
    return result
  }

  private class func dedupKey(
    between event: DedupableEvent,
    and twin: DedupableEvent,
    dedupConfiguration: [String: [String]]
  ) -> String? {
    guard event.isImplicitEvent != twin.isImplicitEvent else {
      return nil
    }
    let (implicitEvent, manualEvent) = event.isImplicitEvent ? (event, twin) : (twin, event)
    return areDuplicates(implicitEvent: implicitEvent, manualEvent: manualEvent, dedupConfiguration: dedupConfiguration)
  }

  private class func log(_ events: [DedupableEvent]) {
    guard let dependencies = try? getDependencies(), !events.isEmpty else {
      return
    }
    for event in events {
      dependencies.eventLogger.doLogEvent(
        event.eventName,
        valueToSum: event.valueToSum,
        parameters: event.parameters?.appEventParameterKeys,
        isImplicitlyLogged: event.isImplicitEvent,
        accessToken: event.accessToken,
        operationalParameters: event.operationalParameters?.appOperationalDataParameterKeys
      )
    }
    if dependencies.eventLogger.flushBehavior != .explicitOnly {
      dependencies.eventLogger.flush(for: .eagerlyFlushingEvent)
    }
  }

  private class func save(_ events: [DedupableEvent], forKey key: String, to dataStore: DataPersisting) {
    guard !events.isEmpty, let data = try? JSONEncoder().encode(events) else {
      dataStore.fb_removeObject(forKey: key)
      return
    }
    dataStore.fb_setObject(data, forKey: key)
  }

  private class func savedEvents(forKey key: String) -> [DedupableEvent] {
    guard let dependencies = try? getDependencies(),
          let data = dependencies.dataStore.fb_data(forKey: key),
          let events = try? JSONDecoder().decode([DedupableEvent].self, from: data) else {
      return []
    }
    return events
  }

  private class func injectDedupeParameters(
    nonDedupedEvent: DedupableEvent,
    dedupedEvent: DedupableEvent,
    prodDedupeKey: String? = nil,
    testDedupKey: String? = nil,
    shouldOverrideNonDedupedEventTime: Bool = false
  ) -> DedupableEvent {
    var result = dedupedEvent
    if result.operationalParameters == nil {
      result.operationalParameters = [String: [String: Any]]()
    }
    if result.operationalParameters?[AppOperationalDataType.iapParameters.rawValue] == nil {
      result.operationalParameters?[AppOperationalDataType.iapParameters.rawValue] = [String: Any]()
    }
    if let prodDedupeKey {
      result.operationalParameters?[AppOperationalDataType.iapParameters.rawValue]?["fb_iap_actual_dedup_result"] = "1"
      // swiftlint:disable:next line_length
      result.operationalParameters?[AppOperationalDataType.iapParameters.rawValue]?["fb_iap_actual_dedup_key_used"] = prodDedupeKey
    }
    if let testDedupKey {
      result.operationalParameters?[AppOperationalDataType.iapParameters.rawValue]?["fb_iap_test_dedup_result"] = "1"
      // swiftlint:disable:next line_length
      result.operationalParameters?[AppOperationalDataType.iapParameters.rawValue]?["fb_iap_test_dedup_key_used"] = testDedupKey
    }
    if shouldOverrideNonDedupedEventTime || dedupedEvent.parameters?["fb_iap_non_deduped_event_time"] == nil {
      result.operationalParameters?[AppOperationalDataType.iapParameters.rawValue]?["fb_iap_non_deduped_event_time"] =
        Self.eventTime(of: nonDedupedEvent)
    }
    return result
  }

  /// The transaction time of an implicit event, or the log time of a manual event, in Unix time.
  private class func eventTime(of event: DedupableEvent) -> TimeInterval? {
    event.isImplicitEvent ? transactionTime(of: event) : logTime(of: event)
  }

  private class func transactionTime(of event: DedupableEvent) -> TimeInterval? {
    guard let transactionDate = event.parameters?[AppEvents.ParameterName.transactionDate.rawValue] as? String,
          let date = dateFormatter.date(from: transactionDate) else {
      return nil
    }
    return _AppEventsUtility.shared.convert(toUnixTime: date)
  }

  private class func logTime(of event: DedupableEvent) -> TimeInterval? {
    let logTime = event.parameters?[AppEvents.ParameterName.logTime.rawValue]
    if let logTimeInt = logTime as? Int {
      return TimeInterval(logTimeInt)
    } else if let logTimeString = logTime as? String,
              let logTimeInt = Int(logTimeString) {
      return TimeInterval(logTimeInt)
    } else if let logTimeDouble = logTime as? Double {
      return TimeInterval(Int(logTimeDouble))
    }
    return nil
  }

  private class func areWithinDedupWindow(
    implicitEvent: DedupableEvent,
    manualEvent: DedupableEvent
  ) -> Bool {
    guard let manualLogTime = logTime(of: manualEvent),
          let implicitTransactionTime = transactionTime(of: implicitEvent) else {
      return false
    }
    return abs(manualLogTime - implicitTransactionTime) <= dedupWindow
  }

  private class func valueCheck(
    implicitEvent: DedupableEvent,
    manualEvent: DedupableEvent,
    dedupConfiguration: [String: [String]]
  ) -> Bool {
    guard let implicitValue = implicitEvent.valueToSum else {
      return false
    }
    let dedupValueKeys = dedupConfiguration[Self.valueToSumKey] ?? [Self.valueToSumKey]
    for dedupKey in dedupValueKeys {
      if dedupKey == valueToSumKey, implicitValue == manualEvent.valueToSum {
        return true
      }
      if implicitValue == manualEvent.parameters?[dedupKey] as? NSNumber {
        return true
      }
    }
    return false
  }

  private class func currencyCheck(
    implicitEvent: DedupableEvent,
    manualEvent: DedupableEvent,
    dedupConfiguration: [String: [String]]
  ) -> Bool {
    guard let implicitCurrency = implicitEvent.parameters?[AppEvents.ParameterName.currency.rawValue] as? String else {
      return false
    }
    let dedupCurrencyKeys = dedupConfiguration[AppEvents.ParameterName.currency.rawValue] ??
      [AppEvents.ParameterName.currency.rawValue]
    for dedupKey in dedupCurrencyKeys {
      if let manualCurrency = manualEvent.parameters?[dedupKey] as? String, implicitCurrency == manualCurrency {
        return true
      }
    }
    return false
  }

  private class func iapKeyCheck(
    implicitEvent: DedupableEvent,
    manualEvent: DedupableEvent,
    dedupConfiguration: [String: [String]]
  ) -> String? {
    let iapKeys = dedupConfiguration.keys
    for iapKey in iapKeys {
      if iapKey == valueToSumKey || iapKey == AppEvents.ParameterName.currency.rawValue {
        continue
      }
      let dedupKeys = dedupConfiguration[iapKey] ?? [iapKey]
      for dedupKey in dedupKeys {
        guard let manualParam = manualEvent.parameters?[dedupKey] else {
          continue
        }
        let implicitParam1 = implicitEvent.parameters?[iapKey] ?? ""
        let implicitValue1 = String(describing: implicitParam1)
        let manualValue = String(describing: manualParam)
        if !implicitValue1.isEmpty, !manualValue.isEmpty, implicitValue1 == manualValue {
          return dedupKey
        }
        // swiftlint:disable:next line_length
        let implicitParam2 = implicitEvent.operationalParameters?[AppOperationalDataType.iapParameters.rawValue]?[iapKey] ?? ""
        let implicitValue2 = String(describing: implicitParam2)
        if !implicitValue2.isEmpty, !manualValue.isEmpty, implicitValue2 == manualValue {
          return dedupKey
        }
      }
    }
    return nil
  }
}

// MARK: - DedupableEvent Struct

struct DedupableEvent: Equatable, Hashable, Codable {
  var eventName: AppEvents.Name
  var valueToSum: NSNumber?
  var parameters: [String: Any]?
  var isImplicitEvent: Bool
  var accessToken: AccessToken?
  var hasBeenProdDeduped = false
  var hasBeenTestDeduped = false
  var operationalParameters: [String: [String: Any]]?

  enum CodingKeys: CodingKey {
    case eventName
    case valueToSum
    case parameters
    case isImplicitEvent
    case accessToken
    case hasBeenProdDeduped
    case hasBeenTestDeduped
    case operationalParameters
  }

  init(
    eventName: AppEvents.Name,
    valueToSum: NSNumber?,
    parameters: [String: Any]?,
    isImplicitEvent: Bool,
    accessToken: AccessToken? = nil,
    hasBeenProdDeduped: Bool = false,
    hasBeenTestDeduped: Bool = false,
    operationalParameters: [String: [String: Any]]? = nil
  ) {
    self.eventName = eventName
    self.valueToSum = valueToSum
    self.parameters = parameters
    self.isImplicitEvent = isImplicitEvent
    self.accessToken = accessToken
    self.hasBeenProdDeduped = hasBeenProdDeduped
    self.hasBeenTestDeduped = hasBeenTestDeduped
    self.operationalParameters = operationalParameters
  }

  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let eventNameString = try container.decode(String.self, forKey: .eventName)
    eventName = AppEvents.Name(eventNameString)
    if let valueToSumData = try? container.decode(Data.self, forKey: .valueToSum) {
      valueToSum = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSNumber.self, from: valueToSumData)
    }
    if let parametersData = try? container.decode(Data.self, forKey: .parameters) {
      parameters = try JSONSerialization.jsonObject(with: parametersData, options: []) as? [String: Any]
    }
    isImplicitEvent = try container.decode(Bool.self, forKey: .isImplicitEvent)
    if let accessTokenData = try? container.decode(Data.self, forKey: .accessToken) {
      accessToken = try NSKeyedUnarchiver.unarchivedObject(ofClass: AccessToken.self, from: accessTokenData)
    }
    hasBeenProdDeduped = try container.decode(Bool.self, forKey: .hasBeenProdDeduped)
    hasBeenTestDeduped = try container.decode(Bool.self, forKey: .hasBeenTestDeduped)
    if let operationalParametersData = try? container.decode(Data.self, forKey: .operationalParameters) {
      // swiftlint:disable:next line_length
      operationalParameters = try JSONSerialization.jsonObject(with: operationalParametersData, options: []) as? [String: [String: Any]]
    }
  }

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(eventName.rawValue, forKey: .eventName)
    if let valueToSum {
      let valueToSumData = try NSKeyedArchiver.archivedData(withRootObject: valueToSum, requiringSecureCoding: false)
      try container.encode(valueToSumData, forKey: .valueToSum)
    }
    if let parameters {
      let parametersData = try JSONSerialization.data(withJSONObject: parameters, options: [])
      try container.encode(parametersData, forKey: .parameters)
    }
    try container.encode(isImplicitEvent, forKey: .isImplicitEvent)
    if let accessToken {
      let accessTokenData = try NSKeyedArchiver.archivedData(withRootObject: accessToken, requiringSecureCoding: false)
      try container.encode(accessTokenData, forKey: .accessToken)
    }
    try container.encode(hasBeenProdDeduped, forKey: .hasBeenProdDeduped)
    try container.encode(hasBeenTestDeduped, forKey: .hasBeenTestDeduped)
    if let operationalParameters {
      let operationalParametersData = try JSONSerialization.data(withJSONObject: operationalParameters, options: [])
      try container.encode(operationalParametersData, forKey: .operationalParameters)
    }
  }

  static func == (lhs: DedupableEvent, rhs: DedupableEvent) -> Bool {
    lhs.eventName == rhs.eventName &&
      lhs.valueToSum == rhs.valueToSum &&
      NSDictionary(dictionary: lhs.parameters ?? [:]).isEqual(to: rhs.parameters ?? [:]) &&
      lhs.isImplicitEvent == rhs.isImplicitEvent &&
      lhs.accessToken == rhs.accessToken &&
      lhs.hasBeenProdDeduped == rhs.hasBeenProdDeduped &&
      lhs.hasBeenTestDeduped == rhs.hasBeenTestDeduped
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(eventName)
    hasher.combine(valueToSum)
    hasher.combine(NSDictionary(dictionary: parameters ?? [:]))
    hasher.combine(isImplicitEvent)
    hasher.combine(accessToken)
    hasher.combine(hasBeenProdDeduped)
    hasher.combine(hasBeenTestDeduped)
  }
}

// MARK: - Extension Helpers

extension [AppEvents.ParameterName: Any] {
  var stringKeys: [String: Any] {
    self.reduce(into: [String: Any]()) { result, pair in
      result[pair.key.rawValue] = pair.value
    }
  }
}

extension [String: Any] {
  var appEventParameterKeys: [AppEvents.ParameterName: Any] {
    self.reduce(into: [AppEvents.ParameterName: Any]()) { result, pair in
      result[AppEvents.ParameterName(rawValue: pair.key)] = pair.value
    }
  }
}

extension [AppOperationalDataType: [String: Any]] {
  var stringKeys: [String: [String: Any]] {
    self.reduce(into: [String: [String: Any]]()) { result, pair in
      result[pair.key.rawValue] = pair.value
    }
  }
}

extension [String: [String: Any]] {
  var appOperationalDataParameterKeys: [AppOperationalDataType: [String: Any]] {
    self.reduce(into: [AppOperationalDataType: [String: Any]]()) { result, pair in
      result[AppOperationalDataType(rawValue: pair.key)] = pair.value
    }
  }
}

// MARK: - Testing

#if DEBUG
extension IAPDedupeProcessor {
  func reset() {
    disable()
    UserDefaults.standard.removeObject(forKey: IAPConstants.implicitlyLoggedDedupableEventsKey)
    UserDefaults.standard.removeObject(forKey: IAPConstants.manuallyLoggedDedupableEventsKey)
    UserDefaults.standard.removeObject(forKey: IAPConstants.recentImplicitDedupableEventsKey)
    UserDefaults.standard.removeObject(forKey: IAPConstants.recentManualDedupableEventsKey)
    Self.configuredDependencies = nil
    synchronized(self) {
      recentManualEvents = []
      recentImplicitEvents = []
      manualEventsAwaitingTransactions = [:]
    }
  }
}
#endif
