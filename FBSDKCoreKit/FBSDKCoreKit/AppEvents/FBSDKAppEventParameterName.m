/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

#import "FBSDKAppEventParameterName.h"

// MARK: - General

// Public

FBSDKAppEventParameterName const FBSDKAppEventParameterNameCurrency = @"fb_currency";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameRegistrationMethod = @"fb_registration_method";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentType = @"fb_content_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameContent = @"fb_content";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentID = @"fb_content_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameSearchString = @"fb_search_string";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameSuccess = @"fb_success";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameMaxRatingValue = @"fb_max_rating_value";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePaymentInfoAvailable = @"fb_payment_info_available";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameNumItems = @"fb_num_items";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameLevel = @"fb_level";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameDescription = @"fb_description";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameAdType = @"ad_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameOrderID = @"fb_order_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameEventName = @"_eventName";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameLogTime = @"_logTime";

// Internal

FBSDKAppEventParameterName const FBSDKAppEventParameterNameImplicitlyLogged = @"_implicitlyLogged";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameInBackground = @"_inBackground";

// MARK: - Push Notifications

// Internal

FBSDKAppEventParameterName const FBSDKAppEventParameterNamePushCampaign = @"fb_push_campaign";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePushAction = @"fb_push_action";

// MARK: - E-Commerce

// Internal

FBSDKAppEventParameterName const FBSDKAppEventParameterNameImplicitlyLoggedPurchase = @"_implicitlyLogged";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameInAppPurchaseType = @"fb_iap_product_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameProductTitle = @"fb_content_title";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTransactionID = @"fb_transaction_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTransactionDate = @"fb_transaction_date";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameOriginalTransactionID = @"fb_original_transaction_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameOriginalTransactionDate = @"fb_original_transaction_date";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameSubscriptionPeriod = @"fb_iap_subs_period";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsStartTrial = @"fb_iap_is_start_trial";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameHasFreeTrial = @"fb_iap_has_free_trial";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTrialPeriod = @"fb_iap_trial_period";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTrialPrice = @"fb_iap_trial_price";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameValidationResult = @"fb_iap_validation_result";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIAPClientLibraryVersion = @"fb_iap_client_library_version";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIAPSDKLibraryVersions = @"fb_iap_sdk_supported_library_versions";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIAPReceiptData = @"receipt_data";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameProductClassification = @"fb_iap_product_classification";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameConsumablesInPurchaseHistory = @"fb_iap_consumables_in_purchase_history";

// MARK: - Time Spent

// Internal

FBSDKAppEventParameterName const FBSDKAppEventParameterNameSessionInterruptions = @"fb_mobile_app_interruptions";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTimeBetweenSessions = @"fb_mobile_time_between_sessions";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameSessionID = @"_session_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameLaunchSource = @"fb_mobile_launch_source";

// MARK: - MetadataCollection

// Internal

FBSDKAppEventParameterName const FBSDKAppEventParameterNameScreenTitle = @"fb_screen_title";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameInboundURL = @"inbound_url";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameOutboundURL = @"outbound_url";

// MARK: - Gameplay and Progression

// Public

FBSDKAppEventParameterName const FBSDKAppEventParameterNameActionType = @"action_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameDifficulty = @"difficulty";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameQuestID = @"quest_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameQuestType = @"quest_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTimeTakenSec = @"time_taken_sec";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameRewardClaimed = @"reward_claimed";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameRewardValue = @"reward_value";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTargetID = @"target_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameScore = @"score";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsHighScore = @"is_high_score";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameGameMode = @"game_mode";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameLeaderboardID = @"leaderboard_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCharacter = @"character";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePreviousRank = @"previous_rank";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameNewRank = @"new_rank";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameLeaderboardName = @"leaderboard_name";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentSemantics = @"content_semantics";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentImportance = @"content_importance";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTutorialVersion = @"tutorial_version";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsReplaying = @"is_replaying";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameContext = @"context";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePhase = @"phase";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameResult = @"result";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameEnemyType = @"enemy_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameBattleID = @"battle_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCurrentEnergy = @"current_energy";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameMaxEnergy = @"max_energy";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTimeToFullRegenSec = @"time_to_full_regen_sec";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePromptShown = @"prompt_shown";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePropID = @"prop_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePropType = @"prop_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameQuantityRemaining = @"quantity_remaining";

// MARK: - Economy and Monetization

// Public

FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictedLTV = @"predicted_ltv";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameObservationDay = @"observation_day";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictionDay = @"prediction_day";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictionScope = @"prediction_scope";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictionRegion = @"prediction_region";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameModelVersion = @"model_version";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameLTVType = @"ltv_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePLTVScore = @"pltv_score";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictedTier = @"predicted_tier";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameConfidenceScore = @"confidence_score";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameDaysSinceInstall = @"days_since_install";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCancellationReason = @"cancellation_reason";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameSubscriptionPeriodDays = @"subscription_period_days";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTrialType = @"trial_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameRenewalCount = @"renewal_count";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePaywallID = @"paywall_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePlacementID = @"placement_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameVirtualCurrencyName = @"virtual_currency_name";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameResourceType = @"resource_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameReasonCategory = @"reason_category";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCoupon = @"coupon";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameShipping = @"shipping";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameTax = @"tax";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameEntryPoint = @"entry_point";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCurrencyBalances = @"currency_balances";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameShopPage = @"shop_page";

// MARK: - In-App Advertising

// Public

FBSDKAppEventParameterName const FBSDKAppEventParameterNameTriggerSource = @"trigger_source";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameUserVirtualCurrencyBalance = @"user_virtual_currency_balance";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCreativeID = @"creative_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameWatchDurationSec = @"watch_duration_sec";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameVideoLengthSec = @"video_length_sec";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCompletionRate = @"completion_rate";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsCompleted = @"is_completed";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameInterruptionReason = @"interruption_reason";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameWatchedDurationSec = @"watched_duration_sec";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameVideoDurationSec = @"video_duration_sec";

// MARK: - Lifecycle and Attribution

// Public

FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignMedium = @"campaign_medium";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignSource = @"campaign_source";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignName = @"campaign_name";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignTerm = @"campaign_term";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignContent = @"campaign_content";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameVerificationStatus = @"verification_status";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameVerificationMethod = @"verification_method";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameAttemptCount = @"attempt_count";

// MARK: - Engagement

// Public

FBSDKAppEventParameterName const FBSDKAppEventParameterNameEntityType = @"entity_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentName = @"content_name";

// MARK: - Retention and Social

// Public

FBSDKAppEventParameterName const FBSDKAppEventParameterNameStreakDays = @"streak_days";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameLoginRewardDay = @"login_reward_day";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameDaysSinceLastSession = @"days_since_last_session";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameGroupID = @"group_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameGroupName = @"group_name";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameGroupType = @"group_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameMemberCount = @"member_count";
FBSDKAppEventParameterName const FBSDKAppEventParameterNamePostID = @"post_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameAuthorID = @"author_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameViewDurationSec = @"view_duration_sec";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameAccountPlatform = @"account_platform";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameAccountIDHash = @"account_id_hash";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsPrimaryAccount = @"is_primary_account";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameDestination = @"destination";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameItemID = @"item_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameChannelType = @"channel_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameInviteCode = @"invite_code";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameSenderLevel = @"sender_level";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameMessageLength = @"message_length";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameHasAttachment = @"has_attachment";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameGiftID = @"gift_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameGiftType = @"gift_type";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameRecipientID = @"recipient_id";
FBSDKAppEventParameterName const FBSDKAppEventParameterNameGiftDirection = @"gift_direction";
