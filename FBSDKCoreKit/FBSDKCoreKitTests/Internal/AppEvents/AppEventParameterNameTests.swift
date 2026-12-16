/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit

import XCTest

final class AppEventParameterNameTests: XCTestCase {
  func testGeneralRawValues() {
    // Public
    XCTAssertEqual(AppEvents.ParameterName.currency.rawValue, "fb_currency")
    XCTAssertEqual(AppEvents.ParameterName.registrationMethod.rawValue, "fb_registration_method")
    XCTAssertEqual(AppEvents.ParameterName.contentType.rawValue, "fb_content_type")
    XCTAssertEqual(AppEvents.ParameterName.content.rawValue, "fb_content")
    XCTAssertEqual(AppEvents.ParameterName.contentID.rawValue, "fb_content_id")
    XCTAssertEqual(AppEvents.ParameterName.searchString.rawValue, "fb_search_string")
    XCTAssertEqual(AppEvents.ParameterName.success.rawValue, "fb_success")
    XCTAssertEqual(AppEvents.ParameterName.maxRatingValue.rawValue, "fb_max_rating_value")
    XCTAssertEqual(AppEvents.ParameterName.paymentInfoAvailable.rawValue, "fb_payment_info_available")
    XCTAssertEqual(AppEvents.ParameterName.numItems.rawValue, "fb_num_items")
    XCTAssertEqual(AppEvents.ParameterName.level.rawValue, "fb_level")
    XCTAssertEqual(AppEvents.ParameterName.description.rawValue, "fb_description")
    XCTAssertEqual(AppEvents.ParameterName.adType.rawValue, "ad_type")
    XCTAssertEqual(AppEvents.ParameterName.orderID.rawValue, "fb_order_id")
    XCTAssertEqual(AppEvents.ParameterName.eventName.rawValue, "_eventName")
    XCTAssertEqual(AppEvents.ParameterName.logTime.rawValue, "_logTime")

    // Internal
    XCTAssertEqual(AppEvents.ParameterName.implicitlyLogged.rawValue, "_implicitlyLogged")
    XCTAssertEqual(AppEvents.ParameterName.inBackground.rawValue, "_inBackground")
  }

  func testPushNotificationRawValues() {
    // Internal
    XCTAssertEqual(AppEvents.ParameterName.pushCampaign.rawValue, "fb_push_campaign")
    XCTAssertEqual(AppEvents.ParameterName.pushAction.rawValue, "fb_push_action")
  }

  func testECommerceRawValues() {
    // Internal
    XCTAssertEqual(AppEvents.ParameterName.implicitlyLoggedPurchase.rawValue, "_implicitlyLogged")
    XCTAssertEqual(AppEvents.ParameterName.inAppPurchaseType.rawValue, "fb_iap_product_type")
    XCTAssertEqual(AppEvents.ParameterName.productTitle.rawValue, "fb_content_title")
    XCTAssertEqual(AppEvents.ParameterName.transactionID.rawValue, "fb_transaction_id")
    XCTAssertEqual(AppEvents.ParameterName.transactionDate.rawValue, "fb_transaction_date")
    XCTAssertEqual(AppEvents.ParameterName.subscriptionPeriod.rawValue, "fb_iap_subs_period")
    XCTAssertEqual(AppEvents.ParameterName.isStartTrial.rawValue, "fb_iap_is_start_trial")
    XCTAssertEqual(AppEvents.ParameterName.hasFreeTrial.rawValue, "fb_iap_has_free_trial")
    XCTAssertEqual(AppEvents.ParameterName.trialPeriod.rawValue, "fb_iap_trial_period")
    XCTAssertEqual(AppEvents.ParameterName.trialPrice.rawValue, "fb_iap_trial_price")
  }

  func testTimeSpentRawValues() {
    // Internal
    XCTAssertEqual(AppEvents.ParameterName.sessionInterruptions.rawValue, "fb_mobile_app_interruptions")
    XCTAssertEqual(AppEvents.ParameterName.timeBetweenSessions.rawValue, "fb_mobile_time_between_sessions")
    XCTAssertEqual(AppEvents.ParameterName.sessionID.rawValue, "_session_id")
    XCTAssertEqual(AppEvents.ParameterName.launchSource.rawValue, "fb_mobile_launch_source")
  }

  func testGameplayAndProgressionRawValues() {
    XCTAssertEqual(AppEvents.ParameterName.actionType.rawValue, "action_type")
    XCTAssertEqual(AppEvents.ParameterName.difficulty.rawValue, "difficulty")
    XCTAssertEqual(AppEvents.ParameterName.questID.rawValue, "quest_id")
    XCTAssertEqual(AppEvents.ParameterName.questType.rawValue, "quest_type")
    XCTAssertEqual(AppEvents.ParameterName.timeTakenSec.rawValue, "time_taken_sec")
    XCTAssertEqual(AppEvents.ParameterName.rewardClaimed.rawValue, "reward_claimed")
    XCTAssertEqual(AppEvents.ParameterName.rewardValue.rawValue, "reward_value")
    XCTAssertEqual(AppEvents.ParameterName.targetID.rawValue, "target_id")
    XCTAssertEqual(AppEvents.ParameterName.score.rawValue, "score")
    XCTAssertEqual(AppEvents.ParameterName.isHighScore.rawValue, "is_high_score")
    XCTAssertEqual(AppEvents.ParameterName.gameMode.rawValue, "game_mode")
    XCTAssertEqual(AppEvents.ParameterName.leaderboardID.rawValue, "leaderboard_id")
    XCTAssertEqual(AppEvents.ParameterName.character.rawValue, "character")
    XCTAssertEqual(AppEvents.ParameterName.previousRank.rawValue, "previous_rank")
    XCTAssertEqual(AppEvents.ParameterName.newRank.rawValue, "new_rank")
    XCTAssertEqual(AppEvents.ParameterName.leaderboardName.rawValue, "leaderboard_name")
    XCTAssertEqual(AppEvents.ParameterName.contentSemantics.rawValue, "content_semantics")
    XCTAssertEqual(AppEvents.ParameterName.contentImportance.rawValue, "content_importance")
    XCTAssertEqual(AppEvents.ParameterName.tutorialVersion.rawValue, "tutorial_version")
    XCTAssertEqual(AppEvents.ParameterName.isReplaying.rawValue, "is_replaying")
    XCTAssertEqual(AppEvents.ParameterName.context.rawValue, "context")
    XCTAssertEqual(AppEvents.ParameterName.phase.rawValue, "phase")
    XCTAssertEqual(AppEvents.ParameterName.result.rawValue, "result")
    XCTAssertEqual(AppEvents.ParameterName.enemyType.rawValue, "enemy_type")
    XCTAssertEqual(AppEvents.ParameterName.battleID.rawValue, "battle_id")
    XCTAssertEqual(AppEvents.ParameterName.currentEnergy.rawValue, "current_energy")
    XCTAssertEqual(AppEvents.ParameterName.maxEnergy.rawValue, "max_energy")
    XCTAssertEqual(AppEvents.ParameterName.timeToFullRegenSec.rawValue, "time_to_full_regen_sec")
    XCTAssertEqual(AppEvents.ParameterName.promptShown.rawValue, "prompt_shown")
    XCTAssertEqual(AppEvents.ParameterName.propID.rawValue, "prop_id")
    XCTAssertEqual(AppEvents.ParameterName.propType.rawValue, "prop_type")
    XCTAssertEqual(AppEvents.ParameterName.quantityRemaining.rawValue, "quantity_remaining")
  }

  func testEconomyAndMonetizationRawValues() {
    XCTAssertEqual(AppEvents.ParameterName.predictedLTV.rawValue, "predicted_ltv")
    XCTAssertEqual(AppEvents.ParameterName.observationDay.rawValue, "observation_day")
    XCTAssertEqual(AppEvents.ParameterName.predictionDay.rawValue, "prediction_day")
    XCTAssertEqual(AppEvents.ParameterName.predictionScope.rawValue, "prediction_scope")
    XCTAssertEqual(AppEvents.ParameterName.predictionRegion.rawValue, "prediction_region")
    XCTAssertEqual(AppEvents.ParameterName.modelVersion.rawValue, "model_version")
    XCTAssertEqual(AppEvents.ParameterName.ltvType.rawValue, "ltv_type")
    XCTAssertEqual(AppEvents.ParameterName.pltvScore.rawValue, "pltv_score")
    XCTAssertEqual(AppEvents.ParameterName.predictedTier.rawValue, "predicted_tier")
    XCTAssertEqual(AppEvents.ParameterName.confidenceScore.rawValue, "confidence_score")
    XCTAssertEqual(AppEvents.ParameterName.daysSinceInstall.rawValue, "days_since_install")
    XCTAssertEqual(AppEvents.ParameterName.cancellationReason.rawValue, "cancellation_reason")
    XCTAssertEqual(AppEvents.ParameterName.subscriptionPeriodDays.rawValue, "subscription_period_days")
    XCTAssertEqual(AppEvents.ParameterName.trialType.rawValue, "trial_type")
    XCTAssertEqual(AppEvents.ParameterName.renewalCount.rawValue, "renewal_count")
    XCTAssertEqual(AppEvents.ParameterName.paywallID.rawValue, "paywall_id")
    XCTAssertEqual(AppEvents.ParameterName.placementID.rawValue, "placement_id")
    XCTAssertEqual(AppEvents.ParameterName.virtualCurrencyName.rawValue, "virtual_currency_name")
    XCTAssertEqual(AppEvents.ParameterName.resourceType.rawValue, "resource_type")
    XCTAssertEqual(AppEvents.ParameterName.reasonCategory.rawValue, "reason_category")
    XCTAssertEqual(AppEvents.ParameterName.coupon.rawValue, "coupon")
    XCTAssertEqual(AppEvents.ParameterName.shipping.rawValue, "shipping")
    XCTAssertEqual(AppEvents.ParameterName.tax.rawValue, "tax")
    XCTAssertEqual(AppEvents.ParameterName.entryPoint.rawValue, "entry_point")
    XCTAssertEqual(AppEvents.ParameterName.currencyBalances.rawValue, "currency_balances")
    XCTAssertEqual(AppEvents.ParameterName.shopPage.rawValue, "shop_page")
  }

  func testInAppAdvertisingRawValues() {
    XCTAssertEqual(AppEvents.ParameterName.triggerSource.rawValue, "trigger_source")
    XCTAssertEqual(AppEvents.ParameterName.userVirtualCurrencyBalance.rawValue, "user_virtual_currency_balance")
    XCTAssertEqual(AppEvents.ParameterName.creativeID.rawValue, "creative_id")
    XCTAssertEqual(AppEvents.ParameterName.watchDurationSec.rawValue, "watch_duration_sec")
    XCTAssertEqual(AppEvents.ParameterName.videoLengthSec.rawValue, "video_length_sec")
    XCTAssertEqual(AppEvents.ParameterName.completionRate.rawValue, "completion_rate")
    XCTAssertEqual(AppEvents.ParameterName.isCompleted.rawValue, "is_completed")
    XCTAssertEqual(AppEvents.ParameterName.interruptionReason.rawValue, "interruption_reason")
    XCTAssertEqual(AppEvents.ParameterName.watchedDurationSec.rawValue, "watched_duration_sec")
    XCTAssertEqual(AppEvents.ParameterName.videoDurationSec.rawValue, "video_duration_sec")
  }

  func testLifecycleAndAttributionRawValues() {
    XCTAssertEqual(AppEvents.ParameterName.campaignMedium.rawValue, "campaign_medium")
    XCTAssertEqual(AppEvents.ParameterName.campaignSource.rawValue, "campaign_source")
    XCTAssertEqual(AppEvents.ParameterName.campaignName.rawValue, "campaign_name")
    XCTAssertEqual(AppEvents.ParameterName.campaignTerm.rawValue, "campaign_term")
    XCTAssertEqual(AppEvents.ParameterName.campaignContent.rawValue, "campaign_content")
    XCTAssertEqual(AppEvents.ParameterName.verificationStatus.rawValue, "verification_status")
    XCTAssertEqual(AppEvents.ParameterName.verificationMethod.rawValue, "verification_method")
    XCTAssertEqual(AppEvents.ParameterName.attemptCount.rawValue, "attempt_count")
  }

  func testEngagementRawValues() {
    XCTAssertEqual(AppEvents.ParameterName.entityType.rawValue, "entity_type")
    XCTAssertEqual(AppEvents.ParameterName.contentName.rawValue, "content_name")
  }

  func testRetentionAndSocialRawValues() {
    XCTAssertEqual(AppEvents.ParameterName.streakDays.rawValue, "streak_days")
    XCTAssertEqual(AppEvents.ParameterName.loginRewardDay.rawValue, "login_reward_day")
    XCTAssertEqual(AppEvents.ParameterName.daysSinceLastSession.rawValue, "days_since_last_session")
    XCTAssertEqual(AppEvents.ParameterName.groupID.rawValue, "group_id")
    XCTAssertEqual(AppEvents.ParameterName.groupName.rawValue, "group_name")
    XCTAssertEqual(AppEvents.ParameterName.groupType.rawValue, "group_type")
    XCTAssertEqual(AppEvents.ParameterName.memberCount.rawValue, "member_count")
    XCTAssertEqual(AppEvents.ParameterName.postID.rawValue, "post_id")
    XCTAssertEqual(AppEvents.ParameterName.authorID.rawValue, "author_id")
    XCTAssertEqual(AppEvents.ParameterName.viewDurationSec.rawValue, "view_duration_sec")
    XCTAssertEqual(AppEvents.ParameterName.accountPlatform.rawValue, "account_platform")
    XCTAssertEqual(AppEvents.ParameterName.accountIDHash.rawValue, "account_id_hash")
    XCTAssertEqual(AppEvents.ParameterName.isPrimaryAccount.rawValue, "is_primary_account")
    XCTAssertEqual(AppEvents.ParameterName.destination.rawValue, "destination")
    XCTAssertEqual(AppEvents.ParameterName.itemID.rawValue, "item_id")
    XCTAssertEqual(AppEvents.ParameterName.channelType.rawValue, "channel_type")
    XCTAssertEqual(AppEvents.ParameterName.inviteCode.rawValue, "invite_code")
    XCTAssertEqual(AppEvents.ParameterName.senderLevel.rawValue, "sender_level")
    XCTAssertEqual(AppEvents.ParameterName.messageLength.rawValue, "message_length")
    XCTAssertEqual(AppEvents.ParameterName.hasAttachment.rawValue, "has_attachment")
    XCTAssertEqual(AppEvents.ParameterName.giftID.rawValue, "gift_id")
    XCTAssertEqual(AppEvents.ParameterName.giftType.rawValue, "gift_type")
    XCTAssertEqual(AppEvents.ParameterName.recipientID.rawValue, "recipient_id")
    XCTAssertEqual(AppEvents.ParameterName.giftDirection.rawValue, "gift_direction")
  }
}
