/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

#import <Foundation/Foundation.h>

/**
 @methodgroup Predefined event names for logging events common to many apps.  Logging occurs through the `logEvent` family of methods on `FBSDKAppEvents`.
 Common event parameters are provided in the `FBSDKAppEventParameterName` constants.
 */

/// typedef for FBSDKAppEventName
typedef NSString *FBSDKAppEventName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(AppEvents.Name);

// MARK: - General Purpose

/// Log this event when the user clicks an ad.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAdClick;

/// Log this event when the user views an ad.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAdImpression;

/// Log this event when a user has completed registration with the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameCompletedRegistration;

/// Log this event when the user has completed a tutorial in the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameCompletedTutorial;

/// A telephone/SMS, email, chat or other type of contact between a customer and your business.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameContact;

/// The customization of products through a configuration tool or other application your business owns.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameCustomizeProduct;

/// The donation of funds to your organization or cause.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameDonate;

/// When a person finds one of your locations via web or application, with an intention to visit (example: find product at a local store).
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameFindLocation;

/// Log this event when the user has rated an item in the app.  The valueToSum passed to logEvent should be the numeric rating.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameRated;

/// The booking of an appointment to visit one of your locations.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSchedule;

/// Log this event when a user has performed a search within the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSearched;

/// The start of a free trial of a product or service you offer (example: trial subscription).
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameStartTrial;

/// The submission of an application for a product, service or program you offer (example: credit card, educational program or job).
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSubmitApplication;

/// The start of a paid subscription for a product or service you offer.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSubscribe;

/// Log this event when a user has viewed a form of content in the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameViewedContent;

// MARK: - E-Commerce

/// Log this event when the user has entered their payment info.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAddedPaymentInfo;

/// Log this event when the user has added an item to their cart.  The valueToSum passed to logEvent should be the item's price.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAddedToCart;

/// Log this event when the user has added an item to their wishlist.  The valueToSum passed to logEvent should be the item's price.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAddedToWishlist;

/// Log this event when the user has entered the checkout process.  The valueToSum passed to logEvent should be the total price in the cart.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameInitiatedCheckout;

/// Log this event when the user has completed a transaction.  The valueToSum passed to logEvent should be the total price of the transaction.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePurchased;

FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePurchaseRestored;

FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSubscribeRestore;

FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePurchaseFailed;

FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSubscribeInitiatedCheckout;

FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSubscribeFailed;

// MARK: - Gaming

/// Log this event when the user has achieved a level in the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAchievedLevel;

/// Log this event when the user has unlocked an achievement in the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameUnlockedAchievement;

/// Log this event when the user has spent app credits.  The valueToSum passed to logEvent should be the number of credits spent.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSpentCredits;

// MARK: - Gameplay and Progression

/// Log this event when the user starts an attempt at a level, stage, chapter, or similar unit of progression.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameLevelStart;

/// Log this event once when a level attempt ends, whether it succeeds, fails, or is abandoned.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameLevelEnd;

/// Log this event when the user completes a quest, mission, challenge, or similar objective.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameQuestComplete;

/// Log this event when the user records or submits a numeric score.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePostScore;

/// Log this event when the user's competitive, league, or leaderboard rank changes.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameRankChange;

/// Log this event when game content, such as a mode, chapter, or character, becomes available to the user for the first time.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameContentUnlock;

/// Log this event when the user starts a tutorial in the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameTutorialStart;

/// Log this event for each repeatable unit of gameplay, such as a spin, card hand, dice roll, turn, or move.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameRoundAction;

/// Log this event when a combat encounter starts, pauses, or ends.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameCombat;

/// Log this event when an energy, life, or attempt balance reaches zero and prevents further play.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameEnergyDepleted;

/// Log this event when the user consumes an inventory item, such as a booster, hint, or power-up.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameUseProp;

// MARK: - Economy and Monetization

/// Log this event when the app computes or refreshes a predicted lifetime value for the user. This is a prediction, not completed revenue.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePredictedLTV;

/// Log this event when a subscription cancellation is confirmed.  The valueToSum passed to logEvent should be the price of the next period that will no longer renew.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSubscriptionCancel;

/// Log this event when a paid subscription renewal is confirmed.  The valueToSum passed to logEvent should be the amount charged.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSubscriptionRenew;

/// Log this event when a paywall is displayed with at least one offer visible.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePaywallView;

/// Log this event when the user earns virtual currency.  The valueToSum passed to logEvent should be the amount earned.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameEarnVirtualCurrency;

/// Log this event when a refund is issued for a previously reported purchase.  The valueToSum passed to logEvent should be the amount refunded.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameRefund;

/// Log this event when the user opens an in-game shop.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameGameShopEnter;

// MARK: - In-App Advertising

/// Log this event when the app offers the user an in-game reward in exchange for watching an ad.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameRewardedAdOpportunity;

/// Log this event when a video ad reaches the app's watched threshold.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAdWatched;

/// Log this event when rewarded ad playback stops before it completes.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameRewardedAdInterrupted;

// MARK: - Lifecycle and Attribution

/// Log this event once when the app receives an install or re-engagement attribution result from its attribution provider.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameCampaignAttribution;

/// Log this event when an account verification attempt reaches a status the app reports, such as started or completed.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAccountVerification;

// MARK: - Engagement

/// Log this event when the user reacts to, follows, or comments on a social object in the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSocialAction;

/// Log this event when the user saves one or more purchasable items to a saved-items collection.  The valueToSum passed to logEvent should be the sum of the items' prices.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSaveItem;

// MARK: - Retention and Social

/// Log this event at most once per day when the user becomes active and receives or is eligible for a daily login experience.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameDailyLogin;

/// Log this event when the user joins a group, guild, clan, alliance, or team.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameGroupJoined;

/// Log this event when the user views a post or other user-generated content.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePostView;

/// Log this event when the user publishes a post or other user-generated content.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNamePostCreated;

/// Log this event once when the user links a social, platform, or other external account to the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameAccountLinked;

/// Log this event when the user shares content, an achievement, a challenge, or a referral link.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameShare;

/// Log this event when the user sends an invitation to another person to join or connect in the app.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameFriendInvite;

/// Log this event when the user sends a chat message. Do not log the message contents.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameChatSent;

/// Log this event when the user sends or receives an in-app gift.
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameGiftTransaction;

// MARK: - Internal

/**
 Internal values exposed to facilitate transition to Swift.
 API Subject to change or removal without warning. Do not use.

 @warning INTERNAL - DO NOT USE
 */
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameInitializeSDK;
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameBackgroundStatusAvailable;
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameBackgroundStatusDenied;
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameBackgroundStatusRestricted;
FOUNDATION_EXPORT FBSDKAppEventName const FBSDKAppEventNameSDKSettingsChanged;
