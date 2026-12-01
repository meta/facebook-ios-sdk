/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

#import <XCTest/XCTest.h>

#import <FBSDKCoreKit_Basics/FBSDKCoreKit_Basics.h>

static NSString *const kEarlyReadFileName = @"com-facebook-sdk-PersistedAnonymousID.json";
static NSString *const kEarlyReadDefaultsKey = @"com.facebook.sdk:anonIDEarlyRead";

@interface FBSDKBasicUtility (EarlyReadTesting)

+ (void)persistNewAnonymousIDIfNeeded;
+ (void)startTrackingEarlyAnonymousIDReadsIfCreatedThisLaunch;
+ (void)resetEarlyAnonymousIDReadStateForTesting;

@end

@interface FBSDKBasicUtilityAnonymousIDEarlyReadTests : XCTestCase

@property (nonatomic, copy) NSString *filePath;

@end

@implementation FBSDKBasicUtilityAnonymousIDEarlyReadTests

- (void)setUp
{
  [super setUp];

  self.filePath = [FBSDKBasicUtility persistenceFilePath:kEarlyReadFileName];
  [FBSDKBasicUtility resetEarlyAnonymousIDReadStateForTesting];
  [NSFileManager.defaultManager removeItemAtPath:self.filePath error:NULL];
}

- (void)tearDown
{
  [FBSDKBasicUtility resetEarlyAnonymousIDReadStateForTesting];
  [NSFileManager.defaultManager removeItemAtPath:self.filePath error:NULL];

  [super tearDown];
}

/// Simulates the first launch: no anonymous ID exists, so `+load` creates it and starts tracking reads.
- (void)simulateLaunchThatCreatesAnonymousID
{
  [FBSDKBasicUtility persistNewAnonymousIDIfNeeded];
  [FBSDKBasicUtility startTrackingEarlyAnonymousIDReadsIfCreatedThisLaunch];
}

// MARK: - Reflection reads

- (void)testRetrievePersistedAnonymousIDViaReflectionIsRecorded
{
  // Adjust reads the anonymous ID by calling this private method through reflection.
  [self simulateLaunchThatCreatesAnonymousID];
  SEL selector = NSSelectorFromString(@"retrievePersistedAnonymousID");
  XCTAssertTrue([FBSDKBasicUtility respondsToSelector:selector]);

  typedef NSString *(*RetrieveFunction)(id, SEL);
  RetrieveFunction retrieve = (RetrieveFunction)[FBSDKBasicUtility methodForSelector:selector];
  NSString *anonymousID = retrieve(FBSDKBasicUtility.class, selector);

  XCTAssertTrue([anonymousID hasPrefix:@"XZ"]);
  XCTAssertTrue([FBSDKBasicUtility anonymousIDWasReadEarly], @"A reflection read should be recorded");
}

- (void)testAnonymousIDIsNotRecorded
{
  // +anonymousID creates the ID on demand, so earlier SDK versions would have served its callers too.
  // Its own file read must also not be recorded, and must not deadlock on the anonymous ID lock.
  [self simulateLaunchThatCreatesAnonymousID];

  NSString *anonymousID = [FBSDKBasicUtility anonymousID];

  XCTAssertTrue([anonymousID hasPrefix:@"XZ"]);
  XCTAssertFalse([FBSDKBasicUtility anonymousIDWasReadEarly], @"+anonymousID should not be recorded");
}

@end
