/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit
@testable import IAPTestsHostApp

import StoreKit
import StoreKitTest
import TestTools
import XCTest

final class IAPDedupeProcessorTests: StoreKitTestCase {

  // swiftlint:disable implicitly_unwrapped_optional
  var dedupeProcessor: IAPDedupeProcessor!
  var eventLogger: TestEventLogger!
  var prodDedupConfig: [String: [String]]!
  var testDedupConfig: [String: [String]]!
  var appEventsConfigurationProvider: TestAppEventsConfigurationProvider!
  var queue: SKPaymentQueue!
  var iapSKProductRequestFactory: TestIAPSKProductsRequestFactory!
  // swiftlint:enable implicitly_unwrapped_optional

  override func setUp() async throws {
    try await super.setUp()
    queue = SKPaymentQueue.default()
    eventLogger = TestEventLogger()
    appEventsConfigurationProvider = TestAppEventsConfigurationProvider()
    prodDedupConfig = [
      "fb_content_id": ["fb_content_id", "fb_product_item_id"],
      "fb_transaction_id": ["fb_transaction_id"],
      "fb_content_title": ["fb_content_title"],
      "fb_description": ["fb_description"],
      "_valueToSum": ["_valueToSum", "fb_product_price_amount"],
      "fb_currency": ["fb_currency", "fb_product_price_currency"],
    ]
    testDedupConfig = [
      "iap_test_key_1": ["iap_test_key_1", "iap_test_key_3"],
      "iap_test_key_2": ["iap_test_key_2"],
      "fb_transaction_id": ["fb_transaction_id"],
    ]
    let appEventsConfig = _AppEventsConfiguration(
      defaultATEStatus: AdvertisingTrackingStatus.unspecified,
      advertiserIDCollectionEnabled: true,
      eventCollectionEnabled: false,
      iapObservationTime: 3600000000000,
      iapManualAndAutoLogDedupWindow: 10000,
      iapProdDedupConfiguration: prodDedupConfig,
      iapTestDedupConfiguration: testDedupConfig
    )
    appEventsConfigurationProvider.stubbedConfiguration = appEventsConfig
    IAPTransactionObserver.shared.configuredDependencies = .init(
      iapTransactionLoggingFactory: IAPTransactionLoggingFactory(),
      paymentQueue: queue,
      appEventsConfigurationProvider: appEventsConfigurationProvider
    )
    IAPTransactionObserver.shared.startObserving()
    IAPDedupeProcessor.configuredDependencies = .init(
      appEventsConfigurationProvider: appEventsConfigurationProvider,
      dataStore: UserDefaults.standard,
      eventLogger: eventLogger,
      transactionObserver: IAPTransactionObserver.shared
    )
    IAPTransactionLogger.configuredDependencies = .init(
      eventLogger: eventLogger,
      appStoreReceiptProvider: Bundle.main
    )
    iapSKProductRequestFactory = TestIAPSKProductsRequestFactory()
    IAPEventResolver.configuredDependencies = .init(
      gateKeeperManager: TestGateKeeperManager.self,
      iapSKProductRequestFactory: iapSKProductRequestFactory
    )
    dedupeProcessor = IAPDedupeProcessor.shared
    dedupeProcessor.disable()
    TestGateKeeperManager.gateKeepers["app_events_if_auto_log_subs"] = true
  }

  override func tearDown() {
    dedupeProcessor.reset()
    IAPTransactionObserver.shared.stopObserving()
    TestGateKeeperManager.gateKeepers["app_events_if_auto_log_subs"] = false
    super.tearDown()
  }

  func testEnableDisable() {
    XCTAssertFalse(dedupeProcessor.isEnabled)
    dedupeProcessor.enable()
    XCTAssertTrue(dedupeProcessor.isEnabled)
    dedupeProcessor.disable()
    XCTAssertFalse(dedupeProcessor.isEnabled)
  }

  func testShouldDedupePurchaseEvent() {
    let validParameters = [
      AppEvents.ParameterName.currency: "USD",
      AppEvents.ParameterName.transactionID: "123456789",
    ]
    XCTAssertTrue(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: 2.99,
        parameters: validParameters
      )
    )
  }

  func testShouldDedupePurchaseEventWithValueParameter() {
    let validParameters: [AppEvents.ParameterName: Any] = [
      AppEvents.ParameterName.currency: "USD",
      AppEvents.ParameterName.transactionID: "123456789",
      AppEvents.ParameterName("_valueToSum"): 2.99,
    ]
    XCTAssertTrue(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: nil,
        parameters: validParameters
      )
    )
  }

  func testShouldDedupePurchaseEventWithAlternateValueParameter() {
    let validParameters: [AppEvents.ParameterName: Any] = [
      AppEvents.ParameterName.currency: "USD",
      AppEvents.ParameterName.transactionID: "123456789",
      AppEvents.ParameterName("fb_product_price_amount"): 2.99,
    ]
    XCTAssertTrue(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: nil,
        parameters: validParameters
      )
    )
  }

  func testShouldDedupePurchaseEventWithAlternateCurrencyParameter() {
    let validParameters = [
      AppEvents.ParameterName("fb_product_price_currency"): "USD",
      AppEvents.ParameterName.transactionID: "123456789",
    ]
    XCTAssertTrue(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: 2.99,
        parameters: validParameters
      )
    )
  }

  func testShouldDedupeSubscribeEvent() {
    let validParameters = [
      AppEvents.ParameterName.currency: "USD",
      AppEvents.ParameterName.transactionID: "123456789",
    ]
    XCTAssertTrue(
      dedupeProcessor.shouldDedupeEvent(
        .subscribe,
        valueToSum: 2.99,
        parameters: validParameters
      )
    )
  }

  func testShouldDedupeStartTrialEvent() {
    let validParameters = [
      AppEvents.ParameterName.currency: "USD",
      AppEvents.ParameterName.transactionID: "123456789",
    ]
    XCTAssertTrue(
      dedupeProcessor.shouldDedupeEvent(
        .startTrial,
        valueToSum: 2.99,
        parameters: validParameters
      )
    )
  }

  func testShouldNotDedupeRestoredEvent() {
    let validParameters = [
      AppEvents.ParameterName.currency: "USD",
      AppEvents.ParameterName.transactionID: "123456789",
    ]
    XCTAssertFalse(
      dedupeProcessor.shouldDedupeEvent(
        .purchaseRestored,
        valueToSum: 2.99,
        parameters: validParameters
      )
    )
  }

  func testShouldNotDedupePurchaseEventMissingValue() {
    let validParameters = [
      AppEvents.ParameterName.currency: "USD",
      AppEvents.ParameterName.transactionID: "123456789",
    ]
    XCTAssertFalse(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: nil,
        parameters: validParameters
      )
    )
  }

  func testShouldNotDedupePurchaseEventMissingCurrency() {
    let invalidParameters = [
      AppEvents.ParameterName.transactionID: "123456789",
    ]
    XCTAssertFalse(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: 2.99,
        parameters: invalidParameters
      )
    )
  }

  func testShouldNotDedupePurchaseEventMissingIAPKey() {
    let invalidParameters = [
      AppEvents.ParameterName.currency: "USD",
    ]
    XCTAssertFalse(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: 2.99,
        parameters: invalidParameters
      )
    )
  }

  func testShouldNotDedupePurchaseEventMissingParameters() {
    XCTAssertFalse(
      dedupeProcessor.shouldDedupeEvent(
        .purchased,
        valueToSum: 2.99,
        parameters: nil
      )
    )
  }

  func testAreDuplicatesContentID() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    guard let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    ) else {
      XCTFail("Should have dedupe key")
      return
    }
    XCTAssertEqual(dedupKey, "fb_content_id")
  }

  func testAreDuplicatesContentIDWithAlternateValue() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 0,
      parameters: [
        "fb_currency": "USD",
        "fb_product_price_amount": 10,
        "fb_content_id": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    guard let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    ) else {
      XCTFail("Should have dedupe key")
      return
    }
    XCTAssertEqual(dedupKey, "fb_content_id")
  }

  func testAreDuplicatesContentIDWithAlternateCurrency() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_product_price_currency": "USD",
        "fb_content_id": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    guard let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    ) else {
      XCTFail("Should have dedupe key")
      return
    }
    XCTAssertEqual(dedupKey, "fb_content_id")
  }

  func testAreDuplicatesProductItemID() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_product_item_id": "12345",
        "_logTime": "1729450978",
      ],
      isImplicitEvent: false
    )
    guard let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    ) else {
      XCTFail("Should have dedupe key")
      return
    }
    XCTAssertEqual(dedupKey, "fb_product_item_id")
  }

  func testAreDuplicatesTestKey() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "iap_test_key_1": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "iap_test_key_3": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    guard let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: testDedupConfig
    ) else {
      XCTFail("Should have dedupe key")
      return
    }
    XCTAssertEqual(dedupKey, "iap_test_key_3")
  }

  func testAreNotDuplicatesEventName() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .subscribe,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    )
    XCTAssertNil(dedupKey)
  }

  func testAreNotDuplicatesValue() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 20,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    )
    XCTAssertNil(dedupKey)
  }

  func testAreNotDuplicatesCurrency() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "EUR",
        "fb_content_id": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    )
    XCTAssertNil(dedupKey)
  }

  func testAreNotDuplicatesTime() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-19 19:02:45Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    )
    XCTAssertNil(dedupKey)
  }

  func testAreNotDuplicatesIAPKey() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "12345",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "123456",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    )
    XCTAssertNil(dedupKey)
  }

  func testAreNotDuplicatesEmptyIAPKey() {
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": "",
        "_logTime": 1729450978,
      ],
      isImplicitEvent: false
    )
    let dedupKey = IAPDedupeProcessor.areDuplicates(
      implicitEvent: implicitEvent,
      manualEvent: manualEvent,
      dedupConfiguration: prodDedupConfig
    )
    XCTAssertNil(dedupKey)
  }

  func testDedupableEventsEqual() {
    let event1 = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true,
      operationalParameters: [
        "iap_parameters": [
          "key_1": "value_1",
        ],
      ]
    )
    let event2 = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_transaction_date": "2024-10-20 19:02:50Z",
        "fb_currency": "USD",
      ],
      isImplicitEvent: true,
      operationalParameters: [
        "iap_parameters": [
          "key_1": "value_1",
        ],
      ]
    )
    XCTAssertEqual(event1, event2)
  }

  func testDedupableEventsNotEqual() {
    let event1 = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
      ],
      isImplicitEvent: true
    )
    let event2 = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_transaction_date": "2024-10-20 19:02:50Z",
        "fb_currency": "EUR",
      ],
      isImplicitEvent: true
    )
    XCTAssertNotEqual(event1, event2)
  }

  func testEncodeDecodeWithNoNils() {
    let dedupableEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10.50,
      parameters: [
        "key_1": "value_1",
        "key_2": 2,
        "key_3": false,
        "key_4": ["value_4", "value_5"],
        "key_5": [
          "1": 1,
          "2": 2,
        ],
      ],
      isImplicitEvent: true,
      accessToken: SampleAccessTokens.validToken,
      hasBeenProdDeduped: true,
      hasBeenTestDeduped: false,
      operationalParameters: [
        "iap_parameters": [
          "key_1": "value_1",
        ],
      ]
    )
    guard let data = try? JSONEncoder().encode(dedupableEvent) else {
      XCTFail("We should be able to encode dedupableEvent")
      return
    }
    guard let decodedEvent = try? JSONDecoder().decode(DedupableEvent.self, from: data) else {
      XCTFail("We should be able to decode a DedupableEvent")
      return
    }
    XCTAssertEqual(dedupableEvent, decodedEvent)
  }

  func testEncodeDecodeWithNils() {
    let dedupableEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: nil,
      parameters: nil,
      isImplicitEvent: true,
      accessToken: nil,
      hasBeenProdDeduped: true,
      hasBeenTestDeduped: false,
      operationalParameters: nil
    )
    guard let data = try? JSONEncoder().encode(dedupableEvent) else {
      XCTFail("We should be able to encode dedupableEvent")
      return
    }
    guard let decodedEvent = try? JSONDecoder().decode(DedupableEvent.self, from: data) else {
      XCTFail("We should be able to decode a DedupableEvent")
      return
    }
    XCTAssertEqual(dedupableEvent, decodedEvent)
  }

  func testProcessSavedEventsLogsEventsPersistedByEarlierSDKVersions() async throws {
    // Earlier SDK versions held dedupable events for the dedupe window and persisted the unsent ones on
    // backgrounding. They must still be deduped and logged after upgrading.
    dedupeProcessor.enable()
    let implicitEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "fb_transaction_date": "2024-10-20 19:02:50Z",
        "fb_content_id": "123456",
      ],
      isImplicitEvent: true,
      operationalParameters: [
        "iap_parameters": [
          "key_1": "value_1",
        ],
      ]
    )
    let manualEvent = DedupableEvent(
      eventName: .purchased,
      valueToSum: 10,
      parameters: [
        "fb_currency": "USD",
        "_logTime": 1729450978,
        "fb_content_id": "123456",
      ],
      isImplicitEvent: false,
      operationalParameters: [
        "iap_parameters": [
          "key_1": "value_1",
        ],
      ]
    )
    UserDefaults.standard.set(
      try JSONEncoder().encode([implicitEvent]),
      forKey: IAPConstants.implicitlyLoggedDedupableEventsKey
    )
    UserDefaults.standard.set(
      try JSONEncoder().encode([manualEvent]),
      forKey: IAPConstants.manuallyLoggedDedupableEventsKey
    )

    dedupeProcessor.processSavedEvents()

    let didLogBoth = await waitUntil { self.eventLogger.capturedEvents.count == 2 }
    XCTAssertTrue(didLogBoth, "Saved events should be logged without waiting for the dedupe window")
    XCTAssertNil(UserDefaults.standard.object(forKey: IAPConstants.implicitlyLoggedDedupableEventsKey))
    XCTAssertNil(UserDefaults.standard.object(forKey: IAPConstants.manuallyLoggedDedupableEventsKey))
    let loggedManualEvent = eventLogger.capturedEvents.first { !$0.isImplicitEvent }
    let iapParameters = loggedManualEvent?.operationalParameters?[.iapParameters]
    XCTAssertEqual(iapParameters?["key_1"] as? String, "value_1")
    XCTAssertEqual(iapParameters?["fb_iap_actual_dedup_result"] as? String, "1")
    XCTAssertEqual(iapParameters?["fb_iap_actual_dedup_key_used"] as? String, "fb_content_id")
    XCTAssertNil(iapParameters?["fb_iap_test_dedup_result"])
    XCTAssertNotNil(iapParameters?["fb_iap_non_deduped_event_time"])
  }
}

// MARK: - Realtime Dedupe

extension IAPDedupeProcessorTests {
  func testImplicitEventIsLoggedImmediately() {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processImplicitPurchase()

    XCTAssertEqual(eventLogger.capturedEvents.count, 1, "An implicit event should not be held for the dedupe window")
    XCTAssertTrue(eventLogger.capturedEvents.first?.isImplicitEvent ?? false)
    XCTAssertNil(dedupeResult(of: eventLogger.capturedEvents.first))
  }

  func testManualEventIsLoggedWithoutWaitingForDedupWindow() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processManualPurchase(contentID: "no_twin")

    let didLog = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLog, "A manual event should not be held for the dedupe window")
    XCTAssertFalse(eventLogger.capturedEvents.first?.isImplicitEvent ?? true)
    XCTAssertNil(dedupeResult(of: eventLogger.capturedEvents.first))
  }

  func testManualEventWaitsForNewTransactionsBeforeLogging() async {
    dedupeProcessor.enable()
    let transactionObserver = useTestTransactionObserver()
    transactionObserver.hold()

    processManualPurchase()

    let didObserve = await waitUntil { transactionObserver.observeCallCount == 1 }
    XCTAssertTrue(didObserve, "A manual event should check for new transactions before it is logged")
    XCTAssertTrue(eventLogger.capturedEvents.isEmpty, "A manual event should not be logged while transactions load")
    transactionObserver.release()
    let didLog = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLog)
  }

  func testManualEventIsTaggedWhenImplicitTwinIsFoundWhileObservingTransactions() async {
    dedupeProcessor.enable()
    let transactionObserver = useTestTransactionObserver()
    let transactionDate = Date()
    transactionObserver.onObserve = { [weak self] in
      self?.processImplicitPurchase(transactionDate: transactionDate)
    }

    processManualPurchase()

    let didLogBoth = await waitUntil { self.eventLogger.capturedEvents.count == 2 }
    XCTAssertTrue(didLogBoth)
    let implicitEvent = eventLogger.capturedEvents.first
    let manualEvent = eventLogger.capturedEvents.last
    XCTAssertTrue(implicitEvent?.isImplicitEvent ?? false)
    XCTAssertNil(dedupeResult(of: implicitEvent), "The implicit copy is logged first and survives")
    XCTAssertFalse(manualEvent?.isImplicitEvent ?? true)
    XCTAssertEqual(dedupeResult(of: manualEvent), "1")
    XCTAssertEqual(iapParameters(of: manualEvent)?["fb_iap_actual_dedup_key_used"] as? String, "fb_content_id")
    XCTAssertEqual(
      iapParameters(of: manualEvent)?["fb_iap_non_deduped_event_time"] as? TimeInterval,
      truncatedUnixTime(transactionDate)
    )
  }

  func testManualEventIsTaggedWhenImplicitTwinWasAlreadyLogged() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processImplicitPurchase()
    processManualPurchase()

    let didLogBoth = await waitUntil { self.eventLogger.capturedEvents.count == 2 }
    XCTAssertTrue(didLogBoth)
    XCTAssertNil(dedupeResult(of: eventLogger.capturedEvents.first))
    XCTAssertFalse(eventLogger.capturedEvents.last?.isImplicitEvent ?? true)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
  }

  func testImplicitEventIsTaggedWhenManualTwinWasAlreadyLogged() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()
    let manualLogTime = Int(Date().timeIntervalSince1970)

    processManualPurchase(logTime: manualLogTime)
    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLogManual)
    processImplicitPurchase(operationalParameters: [.iapParameters: ["key_1": "value_1"]])

    XCTAssertEqual(eventLogger.capturedEvents.count, 2)
    let manualEvent = eventLogger.capturedEvents.first
    let implicitEvent = eventLogger.capturedEvents.last
    XCTAssertNil(dedupeResult(of: manualEvent), "The manual copy was already sent untagged")
    XCTAssertTrue(implicitEvent?.isImplicitEvent ?? false)
    XCTAssertEqual(dedupeResult(of: implicitEvent), "1", "The later copy should carry the dedupe tag")
    XCTAssertEqual(iapParameters(of: implicitEvent)?["fb_iap_actual_dedup_key_used"] as? String, "fb_content_id")
    XCTAssertEqual(
      iapParameters(of: implicitEvent)?["fb_iap_non_deduped_event_time"] as? TimeInterval,
      TimeInterval(manualLogTime)
    )
    XCTAssertEqual(iapParameters(of: implicitEvent)?["key_1"] as? String, "value_1")
  }

  func testImplicitEventIsTaggedWithTestDedupKeyWhenManualTwinWasAlreadyLogged() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processManualPurchase(contentID: nil, extraParameters: [.transactionID: "transaction_1"])
    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLogManual)
    processImplicitPurchase(extraParameters: [.transactionID: "transaction_1"])

    let implicitEvent = eventLogger.capturedEvents.last
    XCTAssertEqual(iapParameters(of: implicitEvent)?["fb_iap_actual_dedup_key_used"] as? String, "fb_transaction_id")
    XCTAssertEqual(iapParameters(of: implicitEvent)?["fb_iap_test_dedup_result"] as? String, "1")
    XCTAssertEqual(iapParameters(of: implicitEvent)?["fb_iap_test_dedup_key_used"] as? String, "fb_transaction_id")
  }

  func testUntaggedManualEventObservesAgainSoALaterImplicitTwinIsTagged() async {
    // StoreKit can report a transaction as unfinished for a moment after it is finished, and apps often log the
    // purchase before finishing it, so the implicit twin may only be found by a later observation.
    dedupeProcessor.enable()
    let transactionObserver = useTestTransactionObserver()
    transactionObserver.onObserve = { [weak self, weak transactionObserver] in
      if transactionObserver?.observeCallCount == 2 {
        self?.processImplicitPurchase()
      }
    }

    processManualPurchase()

    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count >= 1 }
    XCTAssertTrue(didLogManual)
    XCTAssertNil(dedupeResult(of: eventLogger.capturedEvents.first), "No twin had been found when it was logged")
    let didLogImplicit = await waitUntil { self.eventLogger.capturedEvents.count == 2 }
    XCTAssertTrue(didLogImplicit, "A follow-up observation should find the implicit twin within the dedupe window")
    XCTAssertTrue(eventLogger.capturedEvents.last?.isImplicitEvent ?? false)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
  }

  func testTaggedManualEventDoesNotObserveAgain() async throws {
    dedupeProcessor.enable()
    let transactionObserver = useTestTransactionObserver()

    processImplicitPurchase()
    processManualPurchase()

    let didLogBoth = await waitUntil { self.eventLogger.capturedEvents.count == 2 }
    XCTAssertTrue(didLogBoth)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
    try await Task.sleep(nanoseconds: 3_000_000_000)
    XCTAssertEqual(transactionObserver.observeCallCount, 1, "A manual event that found its twin needs no follow-up")
  }

  func testDisableCancelsPendingFollowUpObservations() async throws {
    dedupeProcessor.enable()
    let transactionObserver = useTestTransactionObserver()

    processManualPurchase()
    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLogManual)
    dedupeProcessor.disable()

    try await Task.sleep(nanoseconds: 3_000_000_000)
    XCTAssertEqual(
      transactionObserver.observeCallCount,
      1,
      "Disabling should cancel the follow-up observations still waiting to run"
    )
  }

  func testDisableBeforeAWaitingManualEventIsLoggedSchedulesNoFollowUpObservations() async throws {
    dedupeProcessor.enable()
    let transactionObserver = useTestTransactionObserver()
    transactionObserver.hold()

    processManualPurchase()
    let didStartObservation = await waitUntil { transactionObserver.observeCallCount == 1 }
    XCTAssertTrue(didStartObservation)
    dedupeProcessor.disable()
    transactionObserver.release()
    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLogManual, "A manual event accepted before disabling should still be logged")

    try await Task.sleep(nanoseconds: 3_000_000_000)
    XCTAssertEqual(
      transactionObserver.observeCallCount,
      1,
      "No follow-up observation should be scheduled once dedupe is disabled"
    )
  }

  func testSavedManualEventIsTaggedWhenImplicitTwinWasAlreadyLogged() async throws {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()
    processImplicitPurchase()
    try saveManualPurchase(logTime: Int(Date().timeIntervalSince1970))

    dedupeProcessor.processSavedEvents()

    XCTAssertEqual(eventLogger.capturedEvents.count, 2)
    XCTAssertFalse(eventLogger.capturedEvents.last?.isImplicitEvent ?? true)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
  }

  func testImplicitEventIsTaggedWhenSavedManualTwinWasAlreadyLogged() throws {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()
    try saveManualPurchase(logTime: Int(Date().timeIntervalSince1970))
    dedupeProcessor.processSavedEvents()
    XCTAssertEqual(eventLogger.capturedEvents.count, 1)

    processImplicitPurchase()

    XCTAssertEqual(eventLogger.capturedEvents.count, 2)
    XCTAssertTrue(eventLogger.capturedEvents.last?.isImplicitEvent ?? false)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
  }

  func testLoggedEventCanStillPairWellAfterTheDedupWindowEnds() async {
    // The follow-up observation at the end of the window can queue behind other observations, so a logged event
    // must stay pairable for longer than the window. Pairing itself still requires the twins to be within it.
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()
    let manualLogTime = Int(Date().timeIntervalSince1970) - 16

    processManualPurchase(logTime: manualLogTime)
    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLogManual)
    processImplicitPurchase(transactionDate: Date(timeIntervalSince1970: TimeInterval(manualLogTime + 1)))

    XCTAssertEqual(eventLogger.capturedEvents.count, 2)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
  }

  func testUnpairedManualEventPairsWithImplicitTwinProcessedAfterRelaunch() async {
    // StoreKit can report the transaction only after the app is backgrounded and relaunched, well after the window.
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()
    let purchaseTime = Int(Date().timeIntervalSince1970) - 300

    processManualPurchase(logTime: purchaseTime)
    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLogManual)
    dedupeProcessor.saveNonProcessedEvents()
    XCTAssertNotNil(UserDefaults.standard.object(forKey: IAPConstants.recentManualDedupableEventsKey))
    dedupeProcessor.processSavedEvents()
    XCTAssertEqual(eventLogger.capturedEvents.count, 1, "Restored events should not be logged again")
    XCTAssertNil(UserDefaults.standard.object(forKey: IAPConstants.recentManualDedupableEventsKey))
    processImplicitPurchase(transactionDate: Date(timeIntervalSince1970: TimeInterval(purchaseTime)))

    XCTAssertEqual(eventLogger.capturedEvents.count, 2)
    XCTAssertTrue(eventLogger.capturedEvents.last?.isImplicitEvent ?? false)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
  }

  func testLoggedImplicitEventPairsWithManualTwinAfterBackgrounding() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processImplicitPurchase()
    dedupeProcessor.saveNonProcessedEvents()
    XCTAssertNotNil(UserDefaults.standard.object(forKey: IAPConstants.recentImplicitDedupableEventsKey))
    dedupeProcessor.processSavedEvents()
    processManualPurchase()

    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 2 }
    XCTAssertTrue(didLogManual)
    XCTAssertFalse(eventLogger.capturedEvents.last?.isImplicitEvent ?? true)
    XCTAssertEqual(dedupeResult(of: eventLogger.capturedEvents.last), "1")
  }

  func testEventIsPairedWithAtMostOneTwin() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processImplicitPurchase()
    processManualPurchase()
    processManualPurchase()

    let didLogAll = await waitUntil { self.eventLogger.capturedEvents.count == 3 }
    XCTAssertTrue(didLogAll)
    let taggedEvents = eventLogger.capturedEvents.filter { dedupeResult(of: $0) == "1" }
    XCTAssertEqual(taggedEvents.count, 1, "One implicit event should dedupe at most one manual event")
  }

  func testEventsOutsideDedupWindowAreNotPaired() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processManualPurchase(logTime: Int(Date().timeIntervalSince1970) - 30)
    let didLogManual = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLogManual)
    processImplicitPurchase()

    XCTAssertEqual(eventLogger.capturedEvents.count, 2)
    XCTAssertNil(dedupeResult(of: eventLogger.capturedEvents.last))
  }

  func testSaveNonProcessedEventsPersistsManualEventWaitingForTransactions() async throws {
    dedupeProcessor.enable()
    let transactionObserver = useTestTransactionObserver()
    transactionObserver.hold()
    processManualPurchase()
    let didObserve = await waitUntil { transactionObserver.observeCallCount == 1 }
    XCTAssertTrue(didObserve)

    dedupeProcessor.saveNonProcessedEvents()

    XCTAssertNotNil(UserDefaults.standard.object(forKey: IAPConstants.manuallyLoggedDedupableEventsKey))
    transactionObserver.release()
    try await Task.sleep(nanoseconds: 500_000_000)
    XCTAssertTrue(eventLogger.capturedEvents.isEmpty, "A persisted event should not also be logged by its pending task")
    dedupeProcessor.processSavedEvents()
    let didLog = await waitUntil { self.eventLogger.capturedEvents.count == 1 }
    XCTAssertTrue(didLog, "The persisted event should be logged once it is processed")
  }

  // MARK: Helpers

  private func useTestTransactionObserver() -> TestIAPNewTransactionObserver {
    let transactionObserver = TestIAPNewTransactionObserver()
    IAPDedupeProcessor.configuredDependencies?.transactionObserver = transactionObserver
    return transactionObserver
  }

  private func processImplicitPurchase(
    contentID: String = "content_1",
    transactionDate: Date = Date(),
    extraParameters: [AppEvents.ParameterName: Any] = [:],
    operationalParameters: [AppOperationalDataType: [String: Any]]? = nil
  ) {
    let formatter = DateFormatter()
    formatter.timeZone = TimeZone(abbreviation: "UTC")
    formatter.dateFormat = IAPConstants.transactionDateFormat
    var parameters: [AppEvents.ParameterName: Any] = [
      .currency: "USD",
      .contentID: contentID,
      .transactionDate: formatter.string(from: transactionDate),
    ]
    parameters.merge(extraParameters) { _, new in new }
    dedupeProcessor.processImplicitEvent(
      .purchased,
      valueToSum: 0.99,
      parameters: parameters,
      accessToken: nil,
      operationalParameters: operationalParameters
    )
  }

  private func processManualPurchase(
    contentID: String? = "content_1",
    logTime: Int? = nil,
    extraParameters: [AppEvents.ParameterName: Any] = [:]
  ) {
    var parameters: [AppEvents.ParameterName: Any] = [.currency: "USD"]
    if let contentID {
      parameters[.contentID] = contentID
    }
    if let logTime {
      parameters[.logTime] = logTime
    }
    parameters.merge(extraParameters) { _, new in new }
    dedupeProcessor.processManualEvent(
      .purchased,
      valueToSum: 0.99,
      parameters: parameters,
      accessToken: nil,
      operationalParameters: nil
    )
  }

  private func saveManualPurchase(contentID: String = "content_1", logTime: Int) throws {
    let event = DedupableEvent(
      eventName: .purchased,
      valueToSum: 0.99,
      parameters: [
        "fb_currency": "USD",
        "fb_content_id": contentID,
        "_logTime": logTime,
      ],
      isImplicitEvent: false
    )
    UserDefaults.standard.set(
      try JSONEncoder().encode([event]),
      forKey: IAPConstants.manuallyLoggedDedupableEventsKey
    )
  }

  private func iapParameters(of event: EventStructForTests?) -> [String: Any]? {
    event?.operationalParameters?[.iapParameters]
  }

  private func dedupeResult(of event: EventStructForTests?) -> String? {
    iapParameters(of: event)?["fb_iap_actual_dedup_result"] as? String
  }

  private func truncatedUnixTime(_ date: Date) -> TimeInterval {
    TimeInterval(Int(date.timeIntervalSince1970))
  }

  /// Polls `condition` every 10ms. The timeout is shorter than the 10s dedupe window configured in `setUp`,
  /// so a passing wait proves the event was not held for the window.
  private func waitUntil(timeout: TimeInterval = 5, _ condition: @escaping () -> Bool) async -> Bool {
    let deadline = Date().addingTimeInterval(timeout)
    while Date() < deadline {
      if condition() {
        return true
      }
      try? await Task.sleep(nanoseconds: 10_000_000)
    }
    return condition()
  }
}

// MARK: - Store Kit 2

extension IAPDedupeProcessorTests {
  @available(iOS 17.0, *)
  private func verifiedHistoryReceipt(
    for transactionID: UInt64,
    productID: String,
    deadline: Date
  ) async throws -> VerificationResult<Transaction>? {
    var receipt: VerificationResult<Transaction>?
    for await result in Transaction.all {
      switch result {
      case let .verified(value):
        if value.id == transactionID, value.productID == productID, value.environment == .xcode {
          receipt = result
        }
      case let .unverified(_, error): throw error
      }
    }
    guard Date() <= deadline else { return nil }

    if receipt != nil {
      logStoreKitPhase("verified controlled receipt found in history: id=\(transactionID)")
    }
    return receipt
  }

  @available(iOS 17.0, *)
  private func verifiedControlledReceipt(
    for transactionID: UInt64,
    productID: String
  ) async throws -> VerificationResult<Transaction> {
    let deadline = Date().addingTimeInterval(5)
    var receipt: VerificationResult<Transaction>?
    repeat {
      if let result = await Transaction.latest(for: productID) {
        switch result {
        case let .verified(value):
          if value.id == transactionID,
             value.productID == productID,
             value.environment == .xcode,
             Date() <= deadline { receipt = result }
        case let .unverified(_, error): throw error
        }
      }
      if receipt == nil {
        receipt = try await verifiedHistoryReceipt(for: transactionID, productID: productID, deadline: deadline)
      }
      if receipt != nil || Date() >= deadline { break }
      try await Task.sleep(nanoseconds: 100_000_000)
    } while Date() < deadline
    return try XCTUnwrap(receipt, "Controlled purchase receipt is not available")
  }

  private func executeTransactionFor(_ productID: String) async throws -> (IAPTransaction, Product) {
    logStoreKitPhase("product lookup started")
    let products = try await Product.products(for: [productID])
    logStoreKitPhase("product lookup completed")
    let product = try XCTUnwrap(products.first { $0.id == productID }, "No configured StoreKit product: \(productID)")
    let verification: VerificationResult<Transaction>
    if #available(iOS 17.0, *), product.type == .nonConsumable {
      // Use a controlled non-consumable purchase for SDK deduplication tests.
      // Subscription/trial tests retain Product.purchase() entry semantics.
      logStoreKitPhase("test-session purchase started")
      let purchased = try await testSession.buyProduct(identifier: productID)
      logStoreKitPhase("test-session purchase completed")
      _ = try XCTUnwrap(
        purchased.environment == .xcode ? purchased : nil,
        "Controlled purchase requires the local Xcode environment"
      )
      logStoreKitPhase("verified test receipt lookup started")
      verification = try await verifiedControlledReceipt(for: purchased.id, productID: productID)
      logStoreKitPhase("verified test receipt lookup completed")
      guard case let .verified(value) = verification else {
        throw StoreKitTestCaseError.purchaseFailed
      }
      _ = try XCTUnwrap(
        value.environment == .xcode ? value : nil,
        "Controlled purchase returned a different environment"
      )
    } else {
      logStoreKitPhase("purchase started")
      let result = try await purchaseTestProduct(product)
      logStoreKitPhase("purchase completed")
      guard case let .success(value) = result else {
        throw StoreKitTestCaseError.purchaseFailed
      }
      verification = value
    }
    let transaction: Transaction
    switch verification {
    case let .verified(value): transaction = value
    case let .unverified(_, error): throw error
    }
    _ = try XCTUnwrap(
      transaction.productID == productID ? transaction : nil,
      "Controlled purchase returned a different product"
    )
    let iapTransaction = verification.iapTransaction
    try await finishTestTransaction(transaction)
    logStoreKitPhase("purchase preparation completed")
    return (iapTransaction, product)
  }

  func testDedupWithDuplicatePurchaseEvents() async throws {
    dedupeProcessor.enable()
    let productID = Self.ProductIdentifiers.nonConsumableProduct1.rawValue
    let (iapTransaction, product) = try await executeTransactionFor(productID)
    dedupeProcessor.processManualEvent(
      .purchased,
      valueToSum: iapTransaction.transaction.price?.currencyNumber ?? product.price.currencyNumber,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
        AppEvents.ParameterName.contentID: productID,
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      guard let capturedOperationalParameters = self.eventLogger.capturedOperationalParameters,
            let iapParameters = capturedOperationalParameters[.iapParameters] else {
        return false
      }
      return self.eventLogger.capturedEventName == .purchased &&
        self.eventLogger.capturedValueToSum == 0.99 &&
        capturedParameters[.currency] as? String == "USD" &&
        capturedParameters[.contentID] as? String == productID &&
        iapParameters["fb_iap_actual_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_actual_dedup_key_used"] as? String == "fb_content_id" &&
        iapParameters["fb_iap_test_dedup_result"] == nil &&
        iapParameters["fb_iap_test_dedup_key_used"] == nil &&
        iapParameters["fb_iap_non_deduped_event_time"] != nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testDedupWithDuplicatePurchaseEventsOperationalParameters() async throws {
    logStoreKitPhase("dedup enable started")
    dedupeProcessor.enable()
    logStoreKitPhase("dedup enable completed")
    let productID = Self.ProductIdentifiers.nonConsumableProduct1.rawValue
    let (iapTransaction, product) = try await executeTransactionFor(productID)
    dedupeProcessor.processManualEvent(
      .purchased,
      valueToSum: iapTransaction.transaction.price?.currencyNumber ?? product.price.currencyNumber,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
        AppEvents.ParameterName.transactionID: iapTransaction.transaction.id,
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      guard let capturedOperationalParameters = self.eventLogger.capturedOperationalParameters,
            let iapParameters = capturedOperationalParameters[.iapParameters] else {
        return false
      }
      return self.eventLogger.capturedEventName == .purchased &&
        self.eventLogger.capturedValueToSum == 0.99 &&
        capturedParameters[.currency] as? String == "USD" &&
        iapParameters["fb_iap_actual_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_actual_dedup_key_used"] as? String == "fb_transaction_id" &&
        iapParameters["fb_iap_test_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_test_dedup_key_used"] as? String == "fb_transaction_id" &&
        iapParameters["fb_iap_non_deduped_event_time"] != nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testDedupWithDuplicateSubscribeEvents() async throws {
    dedupeProcessor.enable()
    let productID = Self.ProductIdentifiers.autoRenewingSubscription1.rawValue
    let (iapTransaction, product) = try await executeTransactionFor(productID)
    dedupeProcessor.processManualEvent(
      .subscribe,
      valueToSum: iapTransaction.transaction.price?.currencyNumber ?? product.price.currencyNumber,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
        AppEvents.ParameterName.contentID: productID,
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      guard let capturedOperationalParameters = self.eventLogger.capturedOperationalParameters,
            let iapParameters = capturedOperationalParameters[.iapParameters] else {
        return false
      }
      return self.eventLogger.capturedEventName == .subscribe &&
        self.eventLogger.capturedValueToSum == 2 &&
        capturedParameters[.currency] as? String == "USD" &&
        capturedParameters[.contentID] as? String == productID &&
        iapParameters["fb_iap_actual_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_actual_dedup_key_used"] as? String == "fb_content_id" &&
        iapParameters["fb_iap_test_dedup_result"] == nil &&
        iapParameters["fb_iap_test_dedup_key_used"] == nil &&
        iapParameters["fb_iap_non_deduped_event_time"] != nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testDedupWithDuplicateStartTrialEvents() async throws {
    dedupeProcessor.enable()
    let productID = Self.ProductIdentifiers.autoRenewingSubscription2.rawValue
    let (iapTransaction, product) = try await executeTransactionFor(productID)
    dedupeProcessor.processManualEvent(
      .startTrial,
      valueToSum: iapTransaction.transaction.price?.currencyNumber ?? product.price.currencyNumber,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
        AppEvents.ParameterName.contentID: productID,
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      guard let capturedOperationalParameters = self.eventLogger.capturedOperationalParameters,
            let iapParameters = capturedOperationalParameters[.iapParameters] else {
        return false
      }
      return self.eventLogger.capturedEventName == .startTrial &&
        self.eventLogger.capturedValueToSum == 0 &&
        capturedParameters[.currency] as? String == "USD" &&
        capturedParameters[.contentID] as? String == productID &&
        iapParameters["fb_iap_actual_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_actual_dedup_key_used"] as? String == "fb_content_id" &&
        iapParameters["fb_iap_test_dedup_result"] == nil &&
        iapParameters["fb_iap_test_dedup_key_used"] == nil &&
        iapParameters["fb_iap_non_deduped_event_time"] != nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testDedupWithDuplicatePurchaseEventsTestDedupConfig() async throws {
    // Keep one production match so unordered config keys don't decide this assertion.
    let singleMatchConfig = prodDedupConfig.filter { $0.key != "fb_transaction_id" }
    appEventsConfigurationProvider.stubbedConfiguration = TestAppEventsConfiguration(
      advertiserIDCollectionEnabled: true,
      iapManualAndAutoLogDedupWindow: 10000,
      iapProdDedupConfiguration: singleMatchConfig,
      iapTestDedupConfiguration: testDedupConfig
    )
    dedupeProcessor.enable()
    let productID = Self.ProductIdentifiers.nonConsumableProduct1.rawValue
    let (iapTransaction, product) = try await executeTransactionFor(productID)
    dedupeProcessor.processManualEvent(
      .purchased,
      valueToSum: iapTransaction.transaction.price?.currencyNumber ?? product.price.currencyNumber,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
        AppEvents.ParameterName.contentID: productID,
        AppEvents.ParameterName.transactionID: iapTransaction.transaction.id,
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      guard let capturedOperationalParameters = self.eventLogger.capturedOperationalParameters,
            let iapParameters = capturedOperationalParameters[.iapParameters] else {
        return false
      }
      return self.eventLogger.capturedEventName == .purchased &&
        self.eventLogger.capturedValueToSum == 0.99 &&
        capturedParameters[.currency] as? String == "USD" &&
        capturedParameters[.contentID] as? String == productID &&
        iapParameters["fb_iap_actual_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_actual_dedup_key_used"] as? String == "fb_content_id" &&
        iapParameters["fb_iap_test_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_test_dedup_key_used"] as? String == "fb_transaction_id" &&
        iapParameters["fb_iap_non_deduped_event_time"] != nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testDedupWithNonDuplicatePurchaseEvents() async throws {
    dedupeProcessor.enable()
    let productID = Self.ProductIdentifiers.nonConsumableProduct1.rawValue
    let (iapTransaction, product) = try await executeTransactionFor(productID)
    dedupeProcessor.processManualEvent(
      .purchased,
      valueToSum: iapTransaction.transaction.price?.currencyNumber ?? product.price.currencyNumber,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      return self.eventLogger.capturedEventName == .purchased &&
        self.eventLogger.capturedValueToSum == 0.99 &&
        capturedParameters[.currency] as? String == "USD" &&
        self.eventLogger.capturedOperationalParameters == nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testSeveralManualAndImplicitEventsWithSomeDuplicatesAndSomeNonDuplicates() async {
    dedupeProcessor.enable()
    _ = useTestTransactionObserver()

    processImplicitPurchase(contentID: "content_1")
    processImplicitPurchase(contentID: "content_2")
    processManualPurchase(contentID: "content_1")
    let didLogFirstManual = await waitUntil { self.eventLogger.capturedEvents.count == 3 }
    XCTAssertTrue(didLogFirstManual)
    processImplicitPurchase(contentID: "content_3")
    processManualPurchase(contentID: "content_3")
    let didLogSecondManual = await waitUntil { self.eventLogger.capturedEvents.count == 5 }
    XCTAssertTrue(didLogSecondManual)
    // Without a content ID this manual event has no dedupe key, so it does not pair with the content_2 implicit event.
    processManualPurchase(contentID: nil)
    let didLogAll = await waitUntil { self.eventLogger.capturedEvents.count == 6 }
    XCTAssertTrue(didLogAll)

    let dedupedEvents = eventLogger.capturedEvents.filter { dedupeResult(of: $0) == "1" }
    XCTAssertEqual(dedupedEvents.map { $0.parameters?[.contentID] as? String }, ["content_1", "content_3"])
    XCTAssertTrue(
      dedupedEvents.allSatisfy { !$0.isImplicitEvent },
      "Each manual copy arrived after its implicit twin, so the manual copies are tagged"
    )
  }
}

// MARK: - Store Kit 1

extension IAPDedupeProcessorTests {
  func testDedupWihtDuplicatePurchaseEventsStoreKit1() {
    dedupeProcessor.enable()
    let transactionID = "0"
    let productID = Self.ProductIdentifiers.nonConsumableProduct1
    iapSKProductRequestFactory.stubbedResponse = SampleSKProductsResponse.getResponseFor(productID: productID)
    let now = Date()
    let payment = TestPayment(productIdentifier: productID.rawValue, quantity: 1)
    let transaction = TestPaymentTransaction(identifier: transactionID, state: .purchased, date: now, payment: payment)
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [transaction])
    dedupeProcessor.processManualEvent(
      .purchased,
      valueToSum: 0.99,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
        AppEvents.ParameterName.contentID: productID.rawValue,
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      guard let capturedOperationalParameters = self.eventLogger.capturedOperationalParameters,
            let iapParameters = capturedOperationalParameters[.iapParameters] else {
        return false
      }
      return self.eventLogger.capturedEventName == .purchased &&
        self.eventLogger.capturedValueToSum == 0.99 &&
        capturedParameters[.currency] as? String == "USD" &&
        capturedParameters[.contentID] as? String == productID.rawValue &&
        iapParameters["fb_iap_actual_dedup_result"] as? String == "1" &&
        iapParameters["fb_iap_actual_dedup_key_used"] as? String == "fb_content_id" &&
        iapParameters["fb_iap_test_dedup_result"] == nil &&
        iapParameters["fb_iap_test_dedup_key_used"] == nil &&
        iapParameters["fb_iap_non_deduped_event_time"] != nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    wait(for: [expectation], timeout: 20.0)
  }

  func testDedupWithNonDuplicatePurchaseEventsWithStoreKit1() {
    dedupeProcessor.enable()
    let transactionID = "0"
    let productID = Self.ProductIdentifiers.nonConsumableProduct1
    iapSKProductRequestFactory.stubbedResponse = SampleSKProductsResponse.getResponseFor(productID: productID)
    let now = Date()
    let payment = TestPayment(productIdentifier: productID.rawValue, quantity: 1)
    let transaction = TestPaymentTransaction(identifier: transactionID, state: .purchased, date: now, payment: payment)
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [transaction])
    dedupeProcessor.processManualEvent(
      .purchased,
      valueToSum: 0.99,
      parameters: [
        AppEvents.ParameterName.currency: "USD",
      ],
      accessToken: nil,
      operationalParameters: nil
    )
    let predicate = NSPredicate { _, _ -> Bool in
      guard let capturedParameters = self.eventLogger.capturedParameters else {
        return false
      }
      return self.eventLogger.capturedEventName == .purchased &&
        self.eventLogger.capturedValueToSum == 0.99 &&
        capturedParameters[.currency] as? String == "USD" &&
        self.eventLogger.capturedOperationalParameters == nil
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    wait(for: [expectation], timeout: 20.0)
  }
}
