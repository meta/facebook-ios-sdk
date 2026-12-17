/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import FBSDKCoreKit

final class ProtectedModeManagerTests: XCTestCase {
  let protectedModeManager = ProtectedModeManager()
  var sampleParameters: [AppEvents.ParameterName: Any] = [
    AppEvents.ParameterName.pushCampaign: "fb_mobile_catalog_update",
    AppEvents.ParameterName.productTitle: "Coffee 4",
    AppEvents.ParameterName.logTime: 1686615025,
    AppEvents.ParameterName.implicitlyLogged: true,
  ]

  func testDefaultParameters() {
    let expectedDParameters: Set<String> = [
      "_currency",
      "_valueToSum",
      "fb_availability",
      "fb_body_style",
      "fb_checkin_date",
      "fb_checkout_date",
      "fb_city",
      "fb_condition_of_vehicle",
      "fb_content_ids",
      "fb_content_type",
      "fb_contents",
      "fb_country",
      "fb_currency",
      "fb_delivery_category",
      "fb_departing_arrival_date",
      "fb_departing_departure_date",
      "fb_destination_airport",
      "fb_destination_ids",
      "fb_dma_code",
      "fb_drivetrain",
      "fb_exterior_color",
      "fb_fuel_type",
      "fb_hotel_score",
      "fb_interior_color",
      "fb_lease_end_date",
      "fb_lease_start_date",
      "fb_listing_type",
      "fb_make",
      "fb_mileage.unit",
      "fb_mileage.value",
      "fb_model",
      "fb_neighborhood",
      "fb_num_adults",
      "fb_num_children",
      "fb_num_infants",
      "fb_num_items",
      "fb_order_id",
      "fb_origin_airport",
      "fb_postal_code",
      "fb_predicted_ltv",
      "fb_preferred_baths_range",
      "fb_preferred_beds_range",
      "fb_preferred_neighborhoods",
      "fb_preferred_num_stops",
      "fb_preferred_price_range",
      "fb_preferred_star_ratings",
      "fb_price",
      "fb_property_type",
      "fb_region",
      "fb_returning_arrival_date",
      "fb_returning_departure_date",
      "fb_state_of_vehicle",
      "fb_suggested_destinations",
      "fb_suggested_home_listings",
      "fb_suggested_hotels",
      "fb_suggested_jobs",
      "fb_suggested_local_service_businesses",
      "fb_suggested_location_based_items",
      "fb_suggested_vehicles",
      "fb_transmission",
      "fb_travel_class",
      "fb_travel_end",
      "fb_travel_start",
      "fb_trim",
      "fb_user_bucket",
      "fb_value",
      "fb_vin",
      "fb_year",
      "lead_event_source",
      "predicted_ltv",
      "product_catalog_id",
      "app_user_id",
      "appVersion",
      "_eventName",
      "_eventName_md5",
      "_currency",
      "_implicitlyLogged",
      "_inBackground",
      "_isTimedEvent",
      "_logTime",
      "fb_order_id",
      "_session_id",
      "_ui",
      "_valueToSum",
      "_valueToUpdate",
      "_is_fb_codeless",
      "_is_suggested_event",
      "_fb_pixel_referral_id",
      "fb_pixel_id",
      "trace_id",
      "user_agent",
      "subscription_id",
      "predicted_ltv",
      "event_id",
      "_restrictedParams",
      "_onDeviceParams",
      "purchase_valid_result_type",
      "core_lib_included",
      "login_lib_included",
      "share_lib_included",
      "place_lib_included",
      "messenger_lib_included",
      "applinks_lib_included",
      "marketing_lib_included",
      "_codeless_action",
      "sdk_initialized",
      "billing_client_lib_included",
      "billing_service_lib_included",
      "user_data_keys",
      "device_push_token",
      "fb_mobile_pckg_fp",
      "fb_mobile_app_cert_hash",
      "aggregate_id",
      "anonymous_id",
      "campaign_ids",
      "fb_post_attachment",
      "receipt_data",
      "ad_type",
      "fb_content",
      "fb_content_id",
      "fb_content_type",
      "fb_currency",
      "fb_description",
      "fb_level",
      "fb_max_rating_value",
      "fb_num_items",
      "fb_order_id",
      "fb_payment_info_available",
      "fb_registration_method",
      "fb_search_string",
      "fb_success",
      "pm",
      "_audiencePropertyIds",
      "cs_maca",
      "pm_metadata",
      "_bannedParams",
      "vvp",
      "vvp_md",
      "add_to_messaging_customer_base_for_whatsapp",
    ]
    XCTAssertEqual(
      protectedModeManager.standardParametersDefault,
      expectedDParameters
    )
  }

  func testProcessParametersWithoutEnable() {
    XCTAssertEqual(
      protectedModeManager.processParameters(sampleParameters, eventName: AppEvents.Name.addedToCart)?.count,
      4,
      "It should not do the parameter filtering without enbaled"
    )
  }

  func testProcessParametersWithEnable() {
    protectedModeManager.enable()
    let filteredParams = protectedModeManager.processParameters(sampleParameters, eventName: .addedToCart)
    let expectedKeys: Set<String> = [
      "_logTime",
      "_implicitlyLogged",
      "pm_metadata",
      "pm",
    ]
    let actualKeys = Set(filteredParams?.keys.map { $0.rawValue } ?? [])
    XCTAssertEqual(actualKeys, expectedKeys)
  }

  func testIsProtectedModeApplied1() {
    let isProtectedModeApplied = ProtectedModeManager.isProtectedModeApplied(parameters: sampleParameters)
    XCTAssertFalse(isProtectedModeApplied)
  }

  func testIsProtectedModeApplied2() {
    sampleParameters[AppEvents.ParameterName(rawValue: "pm")] = true
    let isProtectedModeApplied = ProtectedModeManager.isProtectedModeApplied(parameters: sampleParameters)
    XCTAssertTrue(isProtectedModeApplied)
  }

  func testDefaultListKeepsGameParametersForGameEvents() {
    let keys = filteredKeys(
      enabledManager(standardParams: []),
      [.level: "chapter_03", .difficulty: "normal", AppEvents.ParameterName("entity_id"): "candidate"],
      eventName: .levelStart
    )
    XCTAssertEqual(keys, ["fb_level", "difficulty", "pm", "pm_metadata"])
  }

  func testDefaultListRemovesGameParametersFromOtherEvents() {
    let keys = filteredKeys(
      enabledManager(standardParams: []),
      [.actionType: "reaction", AppEvents.ParameterName("predicted_ltv"): "12.34"],
      eventName: .contact
    )
    XCTAssertEqual(keys, ["predicted_ltv", "pm", "pm_metadata"])
  }

  func testServerListAllowsGameParameterForOtherEvents() {
    let keys = filteredKeys(
      enabledManager(standardParams: ["action_type"]),
      [.actionType: "reaction", .entityType: "post"],
      eventName: .contact
    )
    XCTAssertEqual(keys, ["action_type", "pm", "pm_metadata"])
  }

  func testServerListDoesNotAddGameParametersForGameEvents() {
    let keys = filteredKeys(
      enabledManager(standardParams: ["fb_level"]),
      [.level: "chapter_03", .difficulty: "normal"],
      eventName: .levelStart
    )
    XCTAssertEqual(keys, ["fb_level", "pm", "pm_metadata"])
  }

  func enabledManager(standardParams: [String]) -> ProtectedModeManager {
    let manager = ProtectedModeManager()
    let configuration = ServerConfigurationFixtures.configuration(
      withDictionary: ["protectedModeRules": ["standard_params": standardParams]]
    )
    manager.configuredDependencies = .init(
      serverConfigurationProvider: TestServerConfigurationProvider(configuration: configuration)
    )
    manager.enable()
    return manager
  }

  func filteredKeys(
    _ manager: ProtectedModeManager,
    _ parameters: [AppEvents.ParameterName: Any],
    eventName: AppEvents.Name
  ) -> Set<String> {
    Set(manager.processParameters(parameters, eventName: eventName)?.keys.map(\.rawValue) ?? [])
  }
}
