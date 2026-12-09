/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit

import Foundation

final class TestIAPNewTransactionObserver: IAPNewTransactionObserving {
  private let lock = NSLock()
  private var isHolding = false
  private var heldContinuations: [CheckedContinuation<Void, Never>] = []
  private var callCount = 0

  /// Invoked at the start of every observation, standing in for the transactions StoreKit would report.
  var onObserve: (() -> Void)?

  var observeCallCount: Int {
    lock.lock()
    defer { lock.unlock() }
    return callCount
  }

  /// Makes every later observation suspend until `release()` is called.
  func hold() {
    lock.lock()
    isHolding = true
    lock.unlock()
  }

  /// Resumes every suspended observation and stops holding new ones.
  func release() {
    lock.lock()
    isHolding = false
    let continuations = heldContinuations
    heldContinuations = []
    lock.unlock()
    continuations.forEach { $0.resume() }
  }

  func observeNewTransactions() async {
    let shouldHold = lock.withLock {
      callCount += 1
      return isHolding
    }
    onObserve?()
    guard shouldHold else {
      return
    }
    await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
      lock.lock()
      if isHolding {
        heldContinuations.append(continuation)
        lock.unlock()
      } else {
        lock.unlock()
        continuation.resume()
      }
    }
  }
}
