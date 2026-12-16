/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

#import <Foundation/Foundation.h>

/**
 @methodgroup Predefined event name parameters for common additional information to accompany events logged through the `logEvent` family
 of methods on `FBSDKAppEvents`.  Common event names are provided in the `FBAppEventName*` constants.
 */

/// typedef for FBSDKAppEventParameterName
typedef NSString *FBSDKAppEventParameterName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(AppEvents.ParameterName);

/**
 * Parameter key used to specify data for the one or more pieces of content being logged about.
 * Data should be a JSON encoded string.
 * Example:
 * "[{\"id\": \"1234\", \"quantity\": 2, \"item_price\": 5.99}, {\"id\": \"5678\", \"quantity\": 1, \"item_price\": 9.99}]"
 */
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameContent;

/// Parameter key used to specify an ID for the specific piece of content being logged about.  Could be an EAN, article identifier, etc., depending on the nature of the app.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentID;

/// Parameter key used to specify a generic content type/family for the logged event, e.g. "music", "photo", "video".  Options to use will vary based upon what the app is all about.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentType;

/// Parameter key used to specify currency used with logged event.  E.g. "USD", "EUR", "GBP".  See ISO-4217 for specific values.  One reference for these is <http://en.wikipedia.org/wiki/ISO_4217>.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCurrency;

/// Parameter key used to specify a description appropriate to the event being logged.  E.g., the name of the achievement unlocked in the `FBAppEventNameAchievementUnlocked` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameDescription;

/// Parameter key used to specify the level achieved in a `FBAppEventNameAchieved` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameLevel;

/// Parameter key used to specify the maximum rating available for the `FBAppEventNameRate` event.  E.g., "5" or "10".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameMaxRatingValue;

/// Parameter key used to specify how many items are being processed for an `FBAppEventNameInitiatedCheckout` or `FBAppEventNamePurchased` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameNumItems;

/// Parameter key used to specify whether payment info is available for the `FBAppEventNameInitiatedCheckout` event.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePaymentInfoAvailable;

/// Parameter key used to specify method user has used to register for the app, e.g., "Facebook", "email", "Twitter", etc
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameRegistrationMethod;

/// Parameter key used to specify the string provided by the user for a search operation.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameSearchString;

/// Parameter key used to specify whether the activity being logged about was successful or not.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameSuccess;

/** Parameter key used to specify the type of ad in an FBSDKAppEventNameAdImpression
 * or FBSDKAppEventNameAdClick event.
 * E.g. "banner", "interstitial", "rewarded_video", "native" */
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameAdType;

/** Parameter key used to specify the unique ID for all events within a subscription
 * in an FBSDKAppEventNameSubscribe or FBSDKAppEventNameStartTrial event. */
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameOrderID;

/// Parameter key used to specify event name.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameEventName;

/// Parameter key used to specify event log time.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameLogTime;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameImplicitlyLoggedPurchase;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTransactionDate;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameProductTitle;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTransactionID;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameInAppPurchaseType;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameSubscriptionPeriod;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsStartTrial;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameHasFreeTrial;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTrialPeriod;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTrialPrice;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameValidationResult;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIAPClientLibraryVersion;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIAPSDKLibraryVersions;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIAPReceiptData;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameProductClassification;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameConsumablesInPurchaseHistory;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameOriginalTransactionID;

FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameOriginalTransactionDate;

// MARK: - Gameplay and Progression

/// Parameter key used to specify the type of action being logged, e.g. "spin" or "turn" in an `FBSDKAppEventNameRoundAction` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameActionType;

/// Parameter key used to specify the difficulty of a level attempt in an `FBSDKAppEventNameLevelStart` or `FBSDKAppEventNameLevelEnd` event, e.g. "easy", "normal", "hard".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameDifficulty;

/// Parameter key used to specify a stable identifier for the quest in an `FBSDKAppEventNameQuestComplete` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameQuestID;

/// Parameter key used to specify the category of the quest in an `FBSDKAppEventNameQuestComplete` event, e.g. "daily", "story", "event".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameQuestType;

/// Parameter key used to specify the number of seconds from starting the quest until completing it in an `FBSDKAppEventNameQuestComplete` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTimeTakenSec;

/// Parameter key used to specify whether the reward had been granted when the event was logged.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameRewardClaimed;

/// Parameter key used to specify the quantity of the primary reward in an `FBSDKAppEventNameQuestComplete` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameRewardValue;

/// Parameter key used to specify a stable identifier for the quest target in an `FBSDKAppEventNameQuestComplete` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTargetID;

/// Parameter key used to specify the numeric score in an `FBSDKAppEventNamePostScore` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameScore;

/// Parameter key used to specify whether the score is a new personal best in an `FBSDKAppEventNamePostScore` event.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsHighScore;

/// Parameter key used to specify the game mode, e.g. "time_attack".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameGameMode;

/// Parameter key used to specify a stable identifier for the leaderboard a score was submitted to in an `FBSDKAppEventNamePostScore` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameLeaderboardID;

/// Parameter key used to specify a stable identifier for the character associated with the score in an `FBSDKAppEventNamePostScore` event. Do not send a name entered by the user.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCharacter;

/// Parameter key used to specify the rank before the change in an `FBSDKAppEventNameRankChange` event, e.g. "12" or "gold_2".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePreviousRank;

/// Parameter key used to specify the rank after the change in an `FBSDKAppEventNameRankChange` event, in the same format as the previous rank.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameNewRank;

/// Parameter key used to specify a stable identifier for the leaderboard or league in an `FBSDKAppEventNameRankChange` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameLeaderboardName;

/// Parameter key used to specify the kind of content unlocked in an `FBSDKAppEventNameContentUnlock` event: "mode", "chapter", "character", "item", "area", or "other".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentSemantics;

/// Parameter key used to specify the importance of the unlocked content in an `FBSDKAppEventNameContentUnlock` event, from 1 (cosmetic or low impact) to 5 (core progression milestone).
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentImportance;

/// Parameter key used to specify the version of the tutorial in an `FBSDKAppEventNameTutorialStart` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTutorialVersion;

/// Parameter key used to specify whether the user previously completed the tutorial in an `FBSDKAppEventNameTutorialStart` event.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsReplaying;

/// Parameter key used to specify where a gameplay action occurred, such as the board, mode, or round, in an `FBSDKAppEventNameRoundAction` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameContext;

/// Parameter key used to specify the combat phase in an `FBSDKAppEventNameCombat` event: "start", "paused", or "end".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePhase;

/// Parameter key used to specify the combat result in an `FBSDKAppEventNameCombat` event when the phase is "end": "win", "loss", "draw", or "abandoned".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameResult;

/// Parameter key used to specify the category of the combat encounter in an `FBSDKAppEventNameCombat` event, e.g. "boss" or "pvp".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameEnemyType;

/// Parameter key used to specify a stable identifier for the combat encounter in an `FBSDKAppEventNameCombat` event. Do not use a user ID.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameBattleID;

/// Parameter key used to specify the energy remaining after depletion in an `FBSDKAppEventNameEnergyDepleted` event, normally 0.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCurrentEnergy;

/// Parameter key used to specify the maximum energy capacity in an `FBSDKAppEventNameEnergyDepleted` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameMaxEnergy;

/// Parameter key used to specify the number of seconds until energy fully regenerates in an `FBSDKAppEventNameEnergyDepleted` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTimeToFullRegenSec;

/// Parameter key used to specify whether the app offered a way to refill energy, such as a purchase or a rewarded ad, in an `FBSDKAppEventNameEnergyDepleted` event.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePromptShown;

/// Parameter key used to specify a stable identifier for the item used in an `FBSDKAppEventNameUseProp` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePropID;

/// Parameter key used to specify the category of the item used in an `FBSDKAppEventNameUseProp` event, e.g. "hint", "booster", "undo".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePropType;

/// Parameter key used to specify how many of the item remain after use in an `FBSDKAppEventNameUseProp` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameQuantityRemaining;

// MARK: - Economy and Monetization

/// Parameter key used to specify the predicted lifetime value in an `FBSDKAppEventNamePredictedLTV` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictedLTV;

/// Parameter key used to specify the number of full days since first app open when the prediction's input data was observed.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameObservationDay;

/// Parameter key used to specify the day since first app open that the prediction applies to.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictionDay;

/// Parameter key used to specify the scope of the prediction: "global", "regional", or "tier".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictionScope;

/// Parameter key used to specify the region code when the prediction scope is "regional".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictionRegion;

/// Parameter key used to specify the version of the model that produced the prediction.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameModelVersion;

/// Parameter key used to specify the revenue type of the prediction: "IAP", "ADS", "COMBINED", or "SUBSCRIPTION".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameLTVType;

/// Parameter key used to specify the score produced by the prediction model.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePLTVScore;

/// Parameter key used to specify the predicted value tier, e.g. "low", "medium", "high".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePredictedTier;

/// Parameter key used to specify the model's confidence in the prediction, from 0 to 1.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameConfidenceScore;

/// Parameter key used to specify the number of full days since first app open, e.g. in an `FBSDKAppEventNameSubscriptionCancel` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameDaysSinceInstall;

/// Parameter key used to specify the reason code for a cancellation in an `FBSDKAppEventNameSubscriptionCancel` event. Do not send free-form feedback.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCancellationReason;

/// Parameter key used to specify the length in days of one billing period of the subscription.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameSubscriptionPeriodDays;

/// Parameter key used to specify the trial type when the subscription is in or follows a trial.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTrialType;

/// Parameter key used to specify the number of paid renewals, including the current one, in an `FBSDKAppEventNameSubscriptionRenew` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameRenewalCount;

/// Parameter key used to specify a stable identifier for the paywall variant in an `FBSDKAppEventNamePaywallView` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePaywallID;

/// Parameter key used to specify a stable identifier for the screen or placement where an offer was shown.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePlacementID;

/// Parameter key used to specify the virtual currency, e.g. "coins" or "gems".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameVirtualCurrencyName;

/// Parameter key used to specify the category of the virtual resource: "COINS", "GEMS", "ENERGY", "HEARTS", "XP", "TOKENS", "KEYS", "MATERIALS", "TICKETS", or "OTHER".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameResourceType;

/// Parameter key used to specify the reason code for a refund in an `FBSDKAppEventNameRefund` event. Do not send free-form notes.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameReasonCategory;

/// Parameter key used to specify the coupon code associated with the refunded transaction.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCoupon;

/// Parameter key used to specify the shipping amount refunded.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameShipping;

/// Parameter key used to specify the tax amount refunded.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTax;

/// Parameter key used to specify the screen or action that opened the shop in an `FBSDKAppEventNameGameShopEnter` event, e.g. "home", "level_end".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameEntryPoint;

/// Parameter key used to specify the user's virtual currency balances on entering the shop in an `FBSDKAppEventNameGameShopEnter` event. Data should be a JSON encoded string, e.g. "[{\"currency_name\": \"coins\", \"currency_amount\": 320}]".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCurrencyBalances;

/// Parameter key used to specify the shop page shown first in an `FBSDKAppEventNameGameShopEnter` event, e.g. "featured", "currency".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameShopPage;

// MARK: - In-App Advertising

/// Parameter key used to specify what caused the offer in an `FBSDKAppEventNameRewardedAdOpportunity` event, e.g. "energy_depleted", "level_end".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameTriggerSource;

/// Parameter key used to specify the user's balance of the currency relevant to the offer in an `FBSDKAppEventNameRewardedAdOpportunity` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameUserVirtualCurrencyBalance;

/// Parameter key used to specify the creative identifier supplied by the ad system in an `FBSDKAppEventNameAdWatched` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCreativeID;

/// Parameter key used to specify the number of seconds of video played in an `FBSDKAppEventNameAdWatched` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameWatchDurationSec;

/// Parameter key used to specify the full length in seconds of the video in an `FBSDKAppEventNameAdWatched` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameVideoLengthSec;

/// Parameter key used to specify the fraction of the video watched, from 0 to 1, in an `FBSDKAppEventNameAdWatched` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCompletionRate;

/// Parameter key used to specify whether the ad system reported that playback completed in an `FBSDKAppEventNameAdWatched` event.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsCompleted;

/// Parameter key used to specify why playback stopped in an `FBSDKAppEventNameRewardedAdInterrupted` event: "user_closed", "app_backgrounded", "playback_error", "network_error", or "other".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameInterruptionReason;

/// Parameter key used to specify the number of seconds of video played before the interruption in an `FBSDKAppEventNameRewardedAdInterrupted` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameWatchedDurationSec;

/// Parameter key used to specify the full length in seconds of the video in an `FBSDKAppEventNameRewardedAdInterrupted` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameVideoDurationSec;

// MARK: - Lifecycle and Attribution

/// Parameter key used to specify the marketing medium returned by the attribution provider in an `FBSDKAppEventNameCampaignAttribution` event, e.g. "paid_social".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignMedium;

/// Parameter key used to specify the credited source returned by the attribution provider in an `FBSDKAppEventNameCampaignAttribution` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignSource;

/// Parameter key used to specify the campaign name or ID returned by the attribution provider in an `FBSDKAppEventNameCampaignAttribution` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignName;

/// Parameter key used to specify the paid keyword or targeting code returned by the attribution provider in an `FBSDKAppEventNameCampaignAttribution` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignTerm;

/// Parameter key used to specify the creative or content variant returned by the attribution provider in an `FBSDKAppEventNameCampaignAttribution` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameCampaignContent;

/// Parameter key used to specify the status of the attempt in an `FBSDKAppEventNameAccountVerification` event, e.g. "started", "completed", "failed".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameVerificationStatus;

/// Parameter key used to specify the method in an `FBSDKAppEventNameAccountVerification` event, e.g. "sms", "email". Do not send the address, number, or code.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameVerificationMethod;

/// Parameter key used to specify the attempt number, starting at 1, in an `FBSDKAppEventNameAccountVerification` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameAttemptCount;

// MARK: - Engagement

/// Parameter key used to specify the type of object acted on in an `FBSDKAppEventNameSocialAction` event, e.g. "post", "player", "group".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameEntityType;

/// Parameter key used to specify the catalog name of the content, e.g. in an `FBSDKAppEventNameSaveItem` event. Do not send text entered by the user.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameContentName;

// MARK: - Retention and Social

/// Parameter key used to specify the number of consecutive days in the current streak, including today, in an `FBSDKAppEventNameDailyLogin` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameStreakDays;

/// Parameter key used to specify the day in the daily reward cycle, starting at 1, in an `FBSDKAppEventNameDailyLogin` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameLoginRewardDay;

/// Parameter key used to specify the number of full days since the user's previous session in an `FBSDKAppEventNameDailyLogin` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameDaysSinceLastSession;

/// Parameter key used to specify a stable identifier for the group in an `FBSDKAppEventNameGroupJoined` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameGroupID;

/// Parameter key used to specify the catalog name or code of the group in an `FBSDKAppEventNameGroupJoined` event. Do not send a name entered by the user.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameGroupName;

/// Parameter key used to specify the type of group in an `FBSDKAppEventNameGroupJoined` event, e.g. "guild", "clan", "team".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameGroupType;

/// Parameter key used to specify the number of group members after the user joins in an `FBSDKAppEventNameGroupJoined` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameMemberCount;

/// Parameter key used to specify a stable identifier for the post in an `FBSDKAppEventNamePostView` or `FBSDKAppEventNamePostCreated` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNamePostID;

/// Parameter key used to specify an app-scoped identifier for the post author. Do not send a username, contact information, or external account ID.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameAuthorID;

/// Parameter key used to specify the number of seconds the post was visible.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameViewDurationSec;

/// Parameter key used to specify the provider of the linked account in an `FBSDKAppEventNameAccountLinked` event, e.g. "google", "apple", "game_center".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameAccountPlatform;

/// Parameter key used to specify a one-way hash of the linked account's app-scoped identifier. Never send the raw account ID, username, email address, or phone number.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameAccountIDHash;

/// Parameter key used to specify whether the linked account is the user's primary sign-in method.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameIsPrimaryAccount;

/// Parameter key used to specify where content was shared in an `FBSDKAppEventNameShare` event, e.g. "system_share", "message".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameDestination;

/// Parameter key used to specify a stable identifier for the shared content in an `FBSDKAppEventNameShare` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameItemID;

/// Parameter key used to specify the channel used in an `FBSDKAppEventNameFriendInvite` or `FBSDKAppEventNameChatSent` event, e.g. "message", "guild".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameChannelType;

/// Parameter key used to specify a campaign or referral code shared by many invites in an `FBSDKAppEventNameFriendInvite` event. Do not send a code that identifies a person.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameInviteCode;

/// Parameter key used to specify the user's level when sending the invite in an `FBSDKAppEventNameFriendInvite` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameSenderLevel;

/// Parameter key used to specify the number of characters in the message in an `FBSDKAppEventNameChatSent` event. Do not send the message itself.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameMessageLength;

/// Parameter key used to specify whether the message included an attachment in an `FBSDKAppEventNameChatSent` event.  `FBSDKAppEventParameterValueYes` and `FBSDKAppEventParameterValueNo` are good canonical values to use for this parameter.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameHasAttachment;

/// Parameter key used to specify a stable identifier for the gift in an `FBSDKAppEventNameGiftTransaction` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameGiftID;

/// Parameter key used to specify the type of gift in an `FBSDKAppEventNameGiftTransaction` event, e.g. "currency", "item", "energy".
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameGiftType;

/// Parameter key used to specify an app-scoped identifier for the recipient of a sent gift. Do not send a username, contact information, or external account ID.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameRecipientID;

/// Parameter key used to specify whether the gift was "sent" or "received" in an `FBSDKAppEventNameGiftTransaction` event.
FOUNDATION_EXPORT FBSDKAppEventParameterName const FBSDKAppEventParameterNameGiftDirection;
