/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit

import XCTest

final class AppEventNameTests: XCTestCase {
  func testGameplayAndProgressionRawValues() {
    XCTAssertEqual(AppEvents.Name.levelStart.rawValue, "fb_mobile_level_start")
    XCTAssertEqual(AppEvents.Name.levelEnd.rawValue, "fb_mobile_level_end")
    XCTAssertEqual(AppEvents.Name.questComplete.rawValue, "fb_mobile_quest_complete")
    XCTAssertEqual(AppEvents.Name.postScore.rawValue, "fb_mobile_post_score")
    XCTAssertEqual(AppEvents.Name.rankChange.rawValue, "fb_mobile_rank_change")
    XCTAssertEqual(AppEvents.Name.contentUnlock.rawValue, "fb_mobile_content_unlock")
    XCTAssertEqual(AppEvents.Name.tutorialStart.rawValue, "fb_mobile_tutorial_start")
    XCTAssertEqual(AppEvents.Name.roundAction.rawValue, "fb_mobile_round_action")
    XCTAssertEqual(AppEvents.Name.combat.rawValue, "fb_mobile_combat")
    XCTAssertEqual(AppEvents.Name.energyDepleted.rawValue, "fb_mobile_energy_depleted")
    XCTAssertEqual(AppEvents.Name.useProp.rawValue, "fb_mobile_use_prop")
  }

  func testEconomyAndMonetizationRawValues() {
    XCTAssertEqual(AppEvents.Name.predictedLTV.rawValue, "fb_mobile_predicted_ltv")
    XCTAssertEqual(AppEvents.Name.subscriptionCancel.rawValue, "fb_mobile_subscription_cancel")
    XCTAssertEqual(AppEvents.Name.subscriptionRenew.rawValue, "fb_mobile_subscription_renew")
    XCTAssertEqual(AppEvents.Name.paywallView.rawValue, "fb_mobile_paywall_view")
    XCTAssertEqual(AppEvents.Name.earnVirtualCurrency.rawValue, "fb_mobile_earn_virtual_currency")
    XCTAssertEqual(AppEvents.Name.refund.rawValue, "fb_mobile_refund")
    XCTAssertEqual(AppEvents.Name.gameShopEnter.rawValue, "fb_mobile_game_shop_enter")
  }

  func testInAppAdvertisingRawValues() {
    XCTAssertEqual(AppEvents.Name.rewardedAdOpportunity.rawValue, "fb_mobile_rewarded_ad_opportunity")
    XCTAssertEqual(AppEvents.Name.adWatched.rawValue, "fb_mobile_ad_watched")
    XCTAssertEqual(AppEvents.Name.rewardedAdInterrupted.rawValue, "fb_mobile_rewarded_ad_interrupted")
  }

  func testLifecycleAndAttributionRawValues() {
    XCTAssertEqual(AppEvents.Name.campaignAttribution.rawValue, "fb_mobile_campaign_attribution")
    XCTAssertEqual(AppEvents.Name.accountVerification.rawValue, "fb_mobile_account_verification")
  }

  func testEngagementRawValues() {
    XCTAssertEqual(AppEvents.Name.socialAction.rawValue, "fb_mobile_social_action")
    XCTAssertEqual(AppEvents.Name.saveItem.rawValue, "fb_mobile_save_item")
  }

  func testRetentionAndSocialRawValues() {
    XCTAssertEqual(AppEvents.Name.dailyLogin.rawValue, "fb_mobile_daily_login")
    XCTAssertEqual(AppEvents.Name.groupJoined.rawValue, "fb_mobile_group_joined")
    XCTAssertEqual(AppEvents.Name.postView.rawValue, "fb_mobile_post_view")
    XCTAssertEqual(AppEvents.Name.postCreated.rawValue, "fb_mobile_post_created")
    XCTAssertEqual(AppEvents.Name.accountLinked.rawValue, "fb_mobile_account_linked")
    XCTAssertEqual(AppEvents.Name.share.rawValue, "fb_mobile_share")
    XCTAssertEqual(AppEvents.Name.friendInvite.rawValue, "fb_mobile_friend_invite")
    XCTAssertEqual(AppEvents.Name.chatSent.rawValue, "fb_mobile_chat_sent")
    XCTAssertEqual(AppEvents.Name.giftTransaction.rawValue, "fb_mobile_gift_transaction")
  }
}
