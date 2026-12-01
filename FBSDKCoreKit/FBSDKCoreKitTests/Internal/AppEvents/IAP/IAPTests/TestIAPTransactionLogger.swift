/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit
import Foundation

// MARK: - Store Kit 1

final class TestIAPTransactionLogger: IAPTransactionLogging {
  static var storeKit1Transactions: [SKPaymentTransaction] = []

  func logTransaction(_ transaction: SKPaymentTransaction) {
    synchronized(self) {
      Self.storeKit1Transactions.append(transaction)
    }
  }

  private static func resetStoreKit1() {
    storeKit1Transactions = []
  }
}

// MARK: - Store Kit 2

extension TestIAPTransactionLogger {
  static var newStoreKit2Transactions: [IAPTransaction] = []
  static var restoredStoreKit2Transactions: [IAPTransaction] = []
  private static let holdLock = NSLock()
  private static var isHoldingNewTransactions = false
  private static var heldNewTransactionContinuations: [CheckedContinuation<Void, Never>] = []

  /// The number of `logNewTransaction` calls currently suspended by `holdNewTransactionLogging()`.
  static var heldNewTransactionCount: Int {
    holdLock.lock()
    defer { holdLock.unlock() }
    return heldNewTransactionContinuations.count
  }

  /// Suspends later `logNewTransaction` calls, and so the observation pass making them, until released.
  static func holdNewTransactionLogging() {
    holdLock.lock()
    isHoldingNewTransactions = true
    holdLock.unlock()
  }

  static func releaseNewTransactionLogging() {
    holdLock.lock()
    isHoldingNewTransactions = false
    let continuations = heldNewTransactionContinuations
    heldNewTransactionContinuations = []
    holdLock.unlock()
    continuations.forEach { $0.resume() }
  }

  func logNewTransaction(_ transaction: IAPTransaction) async {
    await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
      Self.holdLock.lock()
      if Self.isHoldingNewTransactions {
        Self.heldNewTransactionContinuations.append(continuation)
        Self.holdLock.unlock()
      } else {
        Self.holdLock.unlock()
        continuation.resume()
      }
    }
    synchronized(self) {
      Self.newStoreKit2Transactions.append(transaction)
      IAPTransactionCache.shared.addTransaction(
        transactionID: String(transaction.transaction.id),
        eventName: .purchased,
        productID: transaction.transaction.productID
      )
    }
  }

  func logRestoredTransaction(_ transaction: IAPTransaction) async {
    synchronized(self) {
      Self.restoredStoreKit2Transactions.append(transaction)
      let restored = AppEvents.Name(rawValue: "fb_mobile_purchase_restored")
      IAPTransactionCache.shared.addTransaction(
        transactionID: String(transaction.transaction.id),
        eventName: restored,
        productID: transaction.transaction.productID
      )
    }
  }

  private static func resetStoreKit2() {
    newStoreKit2Transactions = []
    restoredStoreKit2Transactions = []
  }
}

extension TestIAPTransactionLogger {
  static func reset() {
    releaseNewTransactionLogging()
    resetStoreKit2()
    resetStoreKit1()
  }
}
