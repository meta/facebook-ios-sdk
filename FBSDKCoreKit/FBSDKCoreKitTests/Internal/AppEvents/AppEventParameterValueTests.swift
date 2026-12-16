/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit

import XCTest

final class AppEventParameterValueTests: XCTestCase {
  func testGameRawValues() {
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeSpin.rawValue, "spin")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeCardHand.rawValue, "card_hand")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeDiceRoll.rawValue, "dice_roll")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeTurn.rawValue, "turn")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeMove.rawValue, "move")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeTap.rawValue, "tap")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeOther.rawValue, "other")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeReaction.rawValue, "reaction")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeFollow.rawValue, "follow")
    XCTAssertEqual(AppEvents.ParameterValue.actionTypeComment.rawValue, "comment")
    XCTAssertEqual(AppEvents.ParameterValue.phaseStart.rawValue, "start")
    XCTAssertEqual(AppEvents.ParameterValue.phasePaused.rawValue, "paused")
    XCTAssertEqual(AppEvents.ParameterValue.phaseEnd.rawValue, "end")
    XCTAssertEqual(AppEvents.ParameterValue.resultWin.rawValue, "win")
    XCTAssertEqual(AppEvents.ParameterValue.resultLoss.rawValue, "loss")
    XCTAssertEqual(AppEvents.ParameterValue.resultDraw.rawValue, "draw")
    XCTAssertEqual(AppEvents.ParameterValue.resultAbandoned.rawValue, "abandoned")
    XCTAssertEqual(AppEvents.ParameterValue.contentSemanticsMode.rawValue, "mode")
    XCTAssertEqual(AppEvents.ParameterValue.contentSemanticsChapter.rawValue, "chapter")
    XCTAssertEqual(AppEvents.ParameterValue.contentSemanticsCharacter.rawValue, "character")
    XCTAssertEqual(AppEvents.ParameterValue.contentSemanticsItem.rawValue, "item")
    XCTAssertEqual(AppEvents.ParameterValue.contentSemanticsArea.rawValue, "area")
    XCTAssertEqual(AppEvents.ParameterValue.contentSemanticsOther.rawValue, "other")
    XCTAssertEqual(AppEvents.ParameterValue.predictionScopeGlobal.rawValue, "global")
    XCTAssertEqual(AppEvents.ParameterValue.predictionScopeRegional.rawValue, "regional")
    XCTAssertEqual(AppEvents.ParameterValue.predictionScopeTier.rawValue, "tier")
    XCTAssertEqual(AppEvents.ParameterValue.ltvTypeIAP.rawValue, "IAP")
    XCTAssertEqual(AppEvents.ParameterValue.ltvTypeAds.rawValue, "ADS")
    XCTAssertEqual(AppEvents.ParameterValue.ltvTypeCombined.rawValue, "COMBINED")
    XCTAssertEqual(AppEvents.ParameterValue.ltvTypeSubscription.rawValue, "SUBSCRIPTION")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeCoins.rawValue, "COINS")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeGems.rawValue, "GEMS")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeEnergy.rawValue, "ENERGY")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeHearts.rawValue, "HEARTS")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeXP.rawValue, "XP")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeTokens.rawValue, "TOKENS")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeKeys.rawValue, "KEYS")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeMaterials.rawValue, "MATERIALS")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeTickets.rawValue, "TICKETS")
    XCTAssertEqual(AppEvents.ParameterValue.resourceTypeOther.rawValue, "OTHER")
    XCTAssertEqual(AppEvents.ParameterValue.adTypeRewardedVideo.rawValue, "rewarded_video")
    XCTAssertEqual(AppEvents.ParameterValue.adTypeInterstitialVideo.rawValue, "interstitial_video")
    XCTAssertEqual(AppEvents.ParameterValue.interruptionReasonUserClosed.rawValue, "user_closed")
    XCTAssertEqual(AppEvents.ParameterValue.interruptionReasonAppBackgrounded.rawValue, "app_backgrounded")
    XCTAssertEqual(AppEvents.ParameterValue.interruptionReasonPlaybackError.rawValue, "playback_error")
    XCTAssertEqual(AppEvents.ParameterValue.interruptionReasonNetworkError.rawValue, "network_error")
    XCTAssertEqual(AppEvents.ParameterValue.interruptionReasonOther.rawValue, "other")
    XCTAssertEqual(AppEvents.ParameterValue.giftDirectionSent.rawValue, "sent")
    XCTAssertEqual(AppEvents.ParameterValue.giftDirectionReceived.rawValue, "received")
  }
}
