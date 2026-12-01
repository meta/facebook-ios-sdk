/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit
@testable import IAPTestsHostApp

import StoreKitTest
import TestTools
import XCTest

final class IAPTransactionObserverTests: StoreKitTestCase {

  // swiftlint:disable implicitly_unwrapped_optional
  private var queue: TestPaymentQueue!
  private var appEventsConfigurationProvider: TestAppEventsConfigurationProvider!
  // swiftlint:enable implicitly_unwrapped_optiona

  override func setUp() async throws {
    try await super.setUp()
    appEventsConfigurationProvider = TestAppEventsConfigurationProvider()
    appEventsConfigurationProvider.stubbedConfiguration = TestAppEventsConfiguration(iapObservationTime: 10000000000)
    queue = TestPaymentQueue()
    IAPTransactionObserver.shared.reset()
    IAPTransactionObserver.shared.configuredDependencies = .init(
      iapTransactionLoggingFactory: TestIAPTransactionLoggingFactory(),
      paymentQueue: queue,
      appEventsConfigurationProvider: appEventsConfigurationProvider
    )
    IAPTransactionCache.shared.reset()
    TestIAPTransactionLogger.reset()
  }
}

// MARK: - Store Kit 2

extension IAPTransactionObserverTests {
  func testStopObservingCancelsStoreKit2Task() throws {
    IAPTransactionObserver.shared.startObserving()
    let task = try XCTUnwrap(IAPTransactionObserver.shared.storeKit2ObservationTask)
    defer { task.cancel() }

    IAPTransactionObserver.shared.stopObserving()

    XCTAssertTrue(task.isCancelled)
  }

  func testIAPObservationTime() async {
    IAPTransactionObserver.shared.startObserving()
    XCTAssertEqual(IAPTransactionObserver.shared.configuredObservationTime, 10000000000)
    IAPTransactionObserver.shared.stopObserving()
  }

  func testObserveRestoredPurchases() async {
    IAPTransactionObserver.shared.setReleaseDate(Date())
    guard let products =
      try? await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue]) else {
      return
    }
    guard let result = try? await products.first?.purchase() else {
      return
    }
    guard let iapTransaction = try? getIAPTransactionForPurchaseResult(result: result) else {
      return
    }
    await iapTransaction.transaction.finish()
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      let hasRestored = IAPTransactionCache.shared.hasRestoredPurchases
      let didRestore = TestIAPTransactionLogger.restoredStoreKit2Transactions.contains {
        $0.transaction.id == iapTransaction.transaction.id
      }
      return hasRestored && didRestore && TestIAPTransactionLogger.newStoreKit2Transactions.isEmpty
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testObserveEmptyRestoredPurchases() async {
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      let hasRestored = IAPTransactionCache.shared.hasRestoredPurchases
      let noTransactions = TestIAPTransactionLogger.restoredStoreKit2Transactions.isEmpty &&
        TestIAPTransactionLogger.newStoreKit2Transactions.isEmpty
      return hasRestored && noTransactions
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testAlreadyObservedRestoredPurchases() async throws {
    IAPTransactionCache.shared.newCandidatesDate = Date()
    IAPTransactionCache.shared.hasRestoredPurchases = true
    let products = try await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue])
    let product = try XCTUnwrap(products.first, "No configured StoreKit product")
    let result = try await product.purchase()
    guard case let .success(verification) = result else { throw StoreKitTestCaseError.purchaseFailed }
    if case let .unverified(_, error) = verification { throw error }
    let iapTransaction = try getIAPTransactionForPurchaseResult(result: result)
    try await finishTestTransaction(iapTransaction.transaction)
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      TestIAPTransactionLogger.restoredStoreKit2Transactions.isEmpty &&
        !TestIAPTransactionLogger.newStoreKit2Transactions.isEmpty
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testObserveNewTransactionsAfterTransactionMade() async throws {
    IAPTransactionCache.shared.newCandidatesDate = Date()
    IAPTransactionCache.shared.hasRestoredPurchases = true
    let products = try await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue])
    let product = try XCTUnwrap(products.first, "No configured StoreKit product")
    let result = try await product.purchase()
    guard case let .success(verification) = result else { throw StoreKitTestCaseError.purchaseFailed }
    if case let .unverified(_, error) = verification { throw error }
    let iapTransaction = try getIAPTransactionForPurchaseResult(result: result)
    try await finishTestTransaction(iapTransaction.transaction)
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      let didLog = TestIAPTransactionLogger.newStoreKit2Transactions.contains {
        $0.transaction.id == iapTransaction.transaction.id
      }
      guard let newCandidateDate = IAPTransactionCache.shared.newCandidatesDate else {
        return false
      }
      let dateCheck = newCandidateDate == iapTransaction.transaction.purchaseDate
      return TestIAPTransactionLogger.restoredStoreKit2Transactions.isEmpty && didLog && dateCheck
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testObserveNewTransactionsBeforeTransactionMade() async throws {
    IAPTransactionCache.shared.hasRestoredPurchases = true
    IAPTransactionObserver.shared.startObserving()
    let products = try await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue])
    let product = try XCTUnwrap(products.first, "No configured StoreKit product")
    let result = try await product.purchase()
    guard case let .success(verification) = result else { throw StoreKitTestCaseError.purchaseFailed }
    if case let .unverified(_, error) = verification { throw error }
    let iapTransaction = try getIAPTransactionForPurchaseResult(result: result)
    try await finishTestTransaction(iapTransaction.transaction)
    let predicate = NSPredicate { _, _ -> Bool in
      let didLog = TestIAPTransactionLogger.newStoreKit2Transactions.contains {
        $0.transaction.id == iapTransaction.transaction.id
      }
      guard let newCandidateDate = IAPTransactionCache.shared.newCandidatesDate else {
        return false
      }
      let dateCheck = newCandidateDate == iapTransaction.transaction.purchaseDate
      return TestIAPTransactionLogger.restoredStoreKit2Transactions.isEmpty && didLog && dateCheck
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testObserveNewTransactionsDuringAnotherObservationWaitsForAFollowUpObservation() async throws {
    // Uses a single purchase: StoreKit's test environment can stop completing later purchases in a test run.
    IAPTransactionCache.shared.newCandidatesDate = Date()
    IAPTransactionCache.shared.hasRestoredPurchases = true
    IAPTransactionObserver.shared.startObserving()
    // Let the polling loop's initial observation, which finds nothing, finish before purchasing.
    await IAPTransactionObserver.shared.observeNewTransactions()
    TestIAPTransactionLogger.holdNewTransactionLogging()
    defer {
      TestIAPTransactionLogger.releaseNewTransactionLogging()
      IAPTransactionObserver.shared.stopObserving()
    }
    let products = try await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue])
    let product = try XCTUnwrap(products.first, "No configured StoreKit product")
    let result = try await product.purchase()
    guard case let .success(verification) = result else { throw StoreKitTestCaseError.purchaseFailed }
    if case let .unverified(_, error) = verification { throw error }
    let transaction = try getIAPTransactionForPurchaseResult(result: result)
    try await finishTestTransaction(transaction.transaction)
    // The first observation finds the transaction and is suspended while logging it.
    let firstObservation = Task {
      await IAPTransactionObserver.shared.observeNewTransactions()
    }
    let didStartFirstObservation = await waitUntil { TestIAPTransactionLogger.heldNewTransactionCount == 1 }
    XCTAssertTrue(didStartFirstObservation)

    let secondObservationReturned = TestFlag()
    let secondObservation = Task {
      await IAPTransactionObserver.shared.observeNewTransactions()
      secondObservationReturned.set()
    }
    try await Task.sleep(nanoseconds: 300_000_000)
    XCTAssertFalse(
      secondObservationReturned.isSet,
      "A caller should not return while an observation that started before its call is still running"
    )
    TestIAPTransactionLogger.releaseNewTransactionLogging()
    await secondObservation.value
    await firstObservation.value

    let loggedTransactionIDs = TestIAPTransactionLogger.newStoreKit2Transactions.map(\.transaction.id)
    XCTAssertEqual(loggedTransactionIDs, [transaction.transaction.id], "The transaction should be logged once")
  }

  func testObserveEmptyNewTransactions() async {
    let now = Date()
    IAPTransactionCache.shared.hasRestoredPurchases = true
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      let didNotObserve = TestIAPTransactionLogger.newStoreKit2Transactions.isEmpty
      guard let newCandidateDate = IAPTransactionCache.shared.newCandidatesDate else {
        return false
      }
      return didNotObserve && newCandidateDate > now
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testObserveNewTransactionsOldDate() async {
    IAPTransactionCache.shared.hasRestoredPurchases = true
    guard let products =
      try? await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue]) else {
      return
    }
    guard let result = try? await products.first?.purchase() else {
      return
    }
    guard let iapTransaction = try? getIAPTransactionForPurchaseResult(result: result) else {
      return
    }
    await iapTransaction.transaction.finish()
    let now = Date()
    IAPTransactionCache.shared.newCandidatesDate = now
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      let didNotObserve = TestIAPTransactionLogger.newStoreKit2Transactions.isEmpty
      let newCandidateDate = IAPTransactionCache.shared.newCandidatesDate
      return didNotObserve && newCandidateDate == now
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testObserveRestoredAndNewTransactions() async {
    IAPTransactionObserver.shared.setReleaseDate(Date())
    let productIDs = [
      Self.ProductIdentifiers.nonConsumableProduct1.rawValue,
      Self.ProductIdentifiers.nonRenewingSubscription1.rawValue,
    ]
    guard let products = try? await Product.products(for: productIDs) else {
      return
    }
    guard let result1 = try? await products.first?.purchase() else {
      return
    }
    guard let iapTransaction1 = try? getIAPTransactionForPurchaseResult(result: result1) else {
      return
    }
    await iapTransaction1.transaction.finish()
    IAPTransactionObserver.shared.startObserving()
    guard let result2 = try? await products.last?.purchase() else {
      return
    }
    guard let iapTransaction2 = try? getIAPTransactionForPurchaseResult(result: result2) else {
      return
    }
    await iapTransaction2.transaction.finish()
    let predicate = NSPredicate { _, _ -> Bool in
      let didRestore = TestIAPTransactionLogger.restoredStoreKit2Transactions.contains {
        $0.transaction.id == iapTransaction1.transaction.id
      }
      let didObserveNew = TestIAPTransactionLogger.newStoreKit2Transactions.contains {
        $0.transaction.id == iapTransaction2.transaction.id
      }
      let hasRestored = IAPTransactionCache.shared.hasRestoredPurchases
      var dateCheck = false
      if let newCandidateDate = IAPTransactionCache.shared.newCandidatesDate {
        dateCheck = newCandidateDate == iapTransaction2.transaction.purchaseDate
      }
      return didRestore && hasRestored && didObserveNew && dateCheck
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 30.0)
  }

  func testShouldNotObserveOldTransactions() async {
    let now = Date()
    IAPTransactionCache.shared.hasRestoredPurchases = true
    guard let products =
      try? await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue]) else {
      return
    }
    guard let result = try? await products.first?.purchase() else {
      return
    }
    guard let iapTransaction = try? getIAPTransactionForPurchaseResult(result: result) else {
      return
    }
    await iapTransaction.transaction.finish()
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      guard let newCandidateDate = IAPTransactionCache.shared.newCandidatesDate else {
        return false
      }
      return TestIAPTransactionLogger.restoredStoreKit2Transactions.isEmpty &&
        TestIAPTransactionLogger.newStoreKit2Transactions.isEmpty &&
        newCandidateDate > now
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }

  func testShouldNotObserveOldRestoredTransactions() async {
    guard let products =
      try? await Product.products(for: [Self.ProductIdentifiers.nonConsumableProduct1.rawValue]) else {
      return
    }
    guard let result = try? await products.first?.purchase() else {
      return
    }
    guard let iapTransaction = try? getIAPTransactionForPurchaseResult(result: result) else {
      return
    }
    await iapTransaction.transaction.finish()
    let now = Date()
    IAPTransactionCache.shared.newCandidatesDate = now
    IAPTransactionObserver.shared.setReleaseDate(now)
    IAPTransactionObserver.shared.startObserving()
    let predicate = NSPredicate { _, _ -> Bool in
      TestIAPTransactionLogger.restoredStoreKit2Transactions.isEmpty &&
        TestIAPTransactionLogger.newStoreKit2Transactions.isEmpty
    }
    let expectation = XCTNSPredicateExpectation(predicate: predicate, object: nil)
    await fulfillment(of: [expectation], timeout: 20.0)
  }
}

// MARK: - Store Kit 1

extension IAPTransactionObserverTests {
  func testStartObserving() {
    IAPTransactionObserver.shared.startObserving()
    XCTAssertTrue(queue.addTransactionObserverWasCalled)
  }

  func testStopObserving() {
    IAPTransactionObserver.shared.startObserving()
    IAPTransactionObserver.shared.stopObserving()
    XCTAssertTrue(queue.removeTransactionObserverWasCalled)
  }

  func testStopObservingWhenNotAlreadyObserving() {
    IAPTransactionObserver.shared.stopObserving()
    XCTAssertFalse(queue.removeTransactionObserverWasCalled)
  }

  func testObserveNewPurchasedTransaction() {
    let transaction = TestPaymentTransaction(state: .purchased)
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [transaction])
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.count, 1)
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.first, transaction)
  }

  func testObserveNewRestoredTransaction() {
    let transaction = TestPaymentTransaction(state: .restored)
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [transaction])
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.count, 1)
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.first, transaction)
  }

  func testObserveNewPurchasingTransaction() {
    let transaction = TestPaymentTransaction(state: .purchasing)
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [transaction])
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.count, 1)
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.first, transaction)
  }

  func testObserveNewFailedTransaction() {
    let transaction = TestPaymentTransaction(state: .failed)
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [transaction])
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.count, 1)
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.first, transaction)
  }

  func testObserveNewDeferredTransaction() {
    let transaction = TestPaymentTransaction(state: .deferred)
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [transaction])
    XCTAssertTrue(TestIAPTransactionLogger.storeKit1Transactions.isEmpty)
  }

  func testObserveEmptyUpdatedTransactions() {
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: [])
    XCTAssertTrue(TestIAPTransactionLogger.storeKit1Transactions.isEmpty)
  }

  func testObserveMultipleNewTransactions() {
    let transactions = [
      TestPaymentTransaction(state: .failed),
      TestPaymentTransaction(state: .purchasing),
      TestPaymentTransaction(state: .purchased),
      TestPaymentTransaction(state: .restored),
      TestPaymentTransaction(state: .deferred),
    ]
    IAPTransactionObserver.shared.paymentQueue(queue, updatedTransactions: transactions)
    XCTAssertEqual(TestIAPTransactionLogger.storeKit1Transactions.count, 4)
  }
}

// MARK: - Helpers

private final class TestFlag {
  private let lock = NSLock()
  private var value = false

  var isSet: Bool {
    lock.lock()
    defer { lock.unlock() }
    return value
  }

  func set() {
    lock.lock()
    value = true
    lock.unlock()
  }
}

extension IAPTransactionObserverTests {
  private func waitUntil(timeout: TimeInterval = 10, _ condition: @escaping () -> Bool) async -> Bool {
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
