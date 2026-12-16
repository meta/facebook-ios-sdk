/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

#import "FBSDKAppEventName+Internal.h"

// MARK: - General Purpose

// Public

FBSDKAppEventName const FBSDKAppEventNameAdClick = @"AdClick";
FBSDKAppEventName const FBSDKAppEventNameAdImpression = @"AdImpression";
FBSDKAppEventName const FBSDKAppEventNameCompletedRegistration = @"fb_mobile_complete_registration";
FBSDKAppEventName const FBSDKAppEventNameCompletedTutorial = @"fb_mobile_tutorial_completion";
FBSDKAppEventName const FBSDKAppEventNameContact = @"Contact";
FBSDKAppEventName const FBSDKAppEventNameCustomizeProduct = @"CustomizeProduct";
FBSDKAppEventName const FBSDKAppEventNameDonate = @"Donate";
FBSDKAppEventName const FBSDKAppEventNameFindLocation = @"FindLocation";
FBSDKAppEventName const FBSDKAppEventNameRated = @"fb_mobile_rate";
FBSDKAppEventName const FBSDKAppEventNameSchedule = @"Schedule";
FBSDKAppEventName const FBSDKAppEventNameSearched = @"fb_mobile_search";
FBSDKAppEventName const FBSDKAppEventNameStartTrial = @"StartTrial";
FBSDKAppEventName const FBSDKAppEventNameSubmitApplication = @"SubmitApplication";
FBSDKAppEventName const FBSDKAppEventNameSubscribe = @"Subscribe";
FBSDKAppEventName const FBSDKAppEventNameViewedContent = @"fb_mobile_content_view";

// MARK: - Application Lifecycle

// Internal

FBSDKAppEventName const FBSDKAppEventNameInitializeSDK = @"fb_sdk_initialize";
FBSDKAppEventName const FBSDKAppEventNameBackgroundStatusAvailable = @"fb_sdk_background_status_available";
FBSDKAppEventName const FBSDKAppEventNameBackgroundStatusDenied = @"fb_sdk_background_status_denied";
FBSDKAppEventName const FBSDKAppEventNameBackgroundStatusRestricted = @"fb_sdk_background_status_restricted";
FBSDKAppEventName const FBSDKAppEventNameSDKSettingsChanged = @"fb_sdk_settings_changed";

// MARK: - E-Commerce

// Public

FBSDKAppEventName const FBSDKAppEventNameAddedPaymentInfo = @"fb_mobile_add_payment_info";
FBSDKAppEventName const FBSDKAppEventNameAddedToCart = @"fb_mobile_add_to_cart";
FBSDKAppEventName const FBSDKAppEventNameAddedToWishlist = @"fb_mobile_add_to_wishlist";
FBSDKAppEventName const FBSDKAppEventNameInitiatedCheckout = @"fb_mobile_initiated_checkout";
FBSDKAppEventName const FBSDKAppEventNamePurchased = @"fb_mobile_purchase";

// Internal

FBSDKAppEventName const FBSDKAppEventNameProductCatalogUpdate = @"fb_mobile_catalog_update";
FBSDKAppEventName const FBSDKAppEventNamePurchaseFailed = @"fb_mobile_purchase_failed";
FBSDKAppEventName const FBSDKAppEventNamePurchaseRestored = @"fb_mobile_purchase_restored";
FBSDKAppEventName const FBSDKAppEventNameSubscribeInitiatedCheckout = @"SubscriptionInitiatedCheckout";
FBSDKAppEventName const FBSDKAppEventNameSubscribeFailed = @"SubscriptionFailed";
FBSDKAppEventName const FBSDKAppEventNameSubscribeRestore = @"SubscriptionRestore";

// MARK: - Gaming

// Public

FBSDKAppEventName const FBSDKAppEventNameAchievedLevel = @"fb_mobile_level_achieved";
FBSDKAppEventName const FBSDKAppEventNameUnlockedAchievement = @"fb_mobile_achievement_unlocked";
FBSDKAppEventName const FBSDKAppEventNameSpentCredits = @"fb_mobile_spent_credits";

// MARK: - Gameplay and Progression

// Public

FBSDKAppEventName const FBSDKAppEventNameLevelStart = @"fb_mobile_level_start";
FBSDKAppEventName const FBSDKAppEventNameLevelEnd = @"fb_mobile_level_end";
FBSDKAppEventName const FBSDKAppEventNameQuestComplete = @"fb_mobile_quest_complete";
FBSDKAppEventName const FBSDKAppEventNamePostScore = @"fb_mobile_post_score";
FBSDKAppEventName const FBSDKAppEventNameRankChange = @"fb_mobile_rank_change";
FBSDKAppEventName const FBSDKAppEventNameContentUnlock = @"fb_mobile_content_unlock";
FBSDKAppEventName const FBSDKAppEventNameTutorialStart = @"fb_mobile_tutorial_start";
FBSDKAppEventName const FBSDKAppEventNameRoundAction = @"fb_mobile_round_action";
FBSDKAppEventName const FBSDKAppEventNameCombat = @"fb_mobile_combat";
FBSDKAppEventName const FBSDKAppEventNameEnergyDepleted = @"fb_mobile_energy_depleted";
FBSDKAppEventName const FBSDKAppEventNameUseProp = @"fb_mobile_use_prop";

// MARK: - Economy and Monetization

// Public

FBSDKAppEventName const FBSDKAppEventNamePredictedLTV = @"fb_mobile_predicted_ltv";
FBSDKAppEventName const FBSDKAppEventNameSubscriptionCancel = @"fb_mobile_subscription_cancel";
FBSDKAppEventName const FBSDKAppEventNameSubscriptionRenew = @"fb_mobile_subscription_renew";
FBSDKAppEventName const FBSDKAppEventNamePaywallView = @"fb_mobile_paywall_view";
FBSDKAppEventName const FBSDKAppEventNameEarnVirtualCurrency = @"fb_mobile_earn_virtual_currency";
FBSDKAppEventName const FBSDKAppEventNameRefund = @"fb_mobile_refund";
FBSDKAppEventName const FBSDKAppEventNameGameShopEnter = @"fb_mobile_game_shop_enter";

// MARK: - In-App Advertising

// Public

FBSDKAppEventName const FBSDKAppEventNameRewardedAdOpportunity = @"fb_mobile_rewarded_ad_opportunity";
FBSDKAppEventName const FBSDKAppEventNameAdWatched = @"fb_mobile_ad_watched";
FBSDKAppEventName const FBSDKAppEventNameRewardedAdInterrupted = @"fb_mobile_rewarded_ad_interrupted";

// MARK: - Lifecycle and Attribution

// Public

FBSDKAppEventName const FBSDKAppEventNameCampaignAttribution = @"fb_mobile_campaign_attribution";
FBSDKAppEventName const FBSDKAppEventNameAccountVerification = @"fb_mobile_account_verification";

// MARK: - Engagement

// Public

FBSDKAppEventName const FBSDKAppEventNameSocialAction = @"fb_mobile_social_action";
FBSDKAppEventName const FBSDKAppEventNameSaveItem = @"fb_mobile_save_item";

// MARK: - Retention and Social

// Public

FBSDKAppEventName const FBSDKAppEventNameDailyLogin = @"fb_mobile_daily_login";
FBSDKAppEventName const FBSDKAppEventNameGroupJoined = @"fb_mobile_group_joined";
FBSDKAppEventName const FBSDKAppEventNamePostView = @"fb_mobile_post_view";
FBSDKAppEventName const FBSDKAppEventNamePostCreated = @"fb_mobile_post_created";
FBSDKAppEventName const FBSDKAppEventNameAccountLinked = @"fb_mobile_account_linked";
FBSDKAppEventName const FBSDKAppEventNameShare = @"fb_mobile_share";
FBSDKAppEventName const FBSDKAppEventNameFriendInvite = @"fb_mobile_friend_invite";
FBSDKAppEventName const FBSDKAppEventNameChatSent = @"fb_mobile_chat_sent";
FBSDKAppEventName const FBSDKAppEventNameGiftTransaction = @"fb_mobile_gift_transaction";

// MARK: - Push Notifications

// Internal

FBSDKAppEventName const FBSDKAppEventNamePushTokenObtained = @"fb_mobile_obtain_push_token";
FBSDKAppEventName const FBSDKAppEventNamePushOpened = @"fb_mobile_push_opened";

// MARK: - Time Spent

// Internal

FBSDKAppEventName const FBSDKAppEventNameActivatedApp = @"fb_mobile_activate_app";
FBSDKAppEventName const FBSDKAppEventNameDeactivatedApp = @"fb_mobile_deactivate_app";

// MARK: - Auto Setup

// Internal

FBSDKAppEventName const FBSDKAppEventNameOptinAEMAutoSetup = @"fb_mobile_aem_auto_setup_opt_in";
FBSDKAppEventName const FBSDKAppEventNameOptoutAEMAutoSetup = @"fb_mobile_aem_auto_setup_opt_out";
