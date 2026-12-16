/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

#import "FBSDKAppEventParameterValue.h"

FBSDKAppEventParameterValue FBSDKAppEventParameterValueNo = @"0";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueYes = @"1";

// MARK: - Game Parameter Values

FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeSpin = @"spin";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeCardHand = @"card_hand";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeDiceRoll = @"dice_roll";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeTurn = @"turn";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeMove = @"move";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeTap = @"tap";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeOther = @"other";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeReaction = @"reaction";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeFollow = @"follow";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueActionTypeComment = @"comment";

FBSDKAppEventParameterValue FBSDKAppEventParameterValuePhaseStart = @"start";
FBSDKAppEventParameterValue FBSDKAppEventParameterValuePhasePaused = @"paused";
FBSDKAppEventParameterValue FBSDKAppEventParameterValuePhaseEnd = @"end";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueResultWin = @"win";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResultLoss = @"loss";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResultDraw = @"draw";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResultAbandoned = @"abandoned";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueContentSemanticsMode = @"mode";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueContentSemanticsChapter = @"chapter";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueContentSemanticsCharacter = @"character";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueContentSemanticsItem = @"item";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueContentSemanticsArea = @"area";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueContentSemanticsOther = @"other";

FBSDKAppEventParameterValue FBSDKAppEventParameterValuePredictionScopeGlobal = @"global";
FBSDKAppEventParameterValue FBSDKAppEventParameterValuePredictionScopeRegional = @"regional";
FBSDKAppEventParameterValue FBSDKAppEventParameterValuePredictionScopeTier = @"tier";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueLTVTypeIAP = @"IAP";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueLTVTypeAds = @"ADS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueLTVTypeCombined = @"COMBINED";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueLTVTypeSubscription = @"SUBSCRIPTION";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeCoins = @"COINS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeGems = @"GEMS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeEnergy = @"ENERGY";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeHearts = @"HEARTS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeXP = @"XP";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeTokens = @"TOKENS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeKeys = @"KEYS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeMaterials = @"MATERIALS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeTickets = @"TICKETS";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueResourceTypeOther = @"OTHER";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueAdTypeRewardedVideo = @"rewarded_video";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueAdTypeInterstitialVideo = @"interstitial_video";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueInterruptionReasonUserClosed = @"user_closed";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueInterruptionReasonAppBackgrounded = @"app_backgrounded";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueInterruptionReasonPlaybackError = @"playback_error";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueInterruptionReasonNetworkError = @"network_error";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueInterruptionReasonOther = @"other";

FBSDKAppEventParameterValue FBSDKAppEventParameterValueGiftDirectionSent = @"sent";
FBSDKAppEventParameterValue FBSDKAppEventParameterValueGiftDirectionReceived = @"received";
