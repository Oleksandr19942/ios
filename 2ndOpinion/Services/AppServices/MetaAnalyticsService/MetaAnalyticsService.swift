//
//  MetaAnalyticsService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.04.2026.
//

import AppTrackingTransparency
import UIKit
import Foundation

#if canImport(FBSDKCoreKit)
import FBSDKCoreKit
#endif

@MainActor
final class MetaAnalyticsService {
    static let shared = MetaAnalyticsService()

    private let trackingRequestStateKey = "meta_tracking_request_state"

    private init() {}

    func configureIfAvailable(application: UIApplication, launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        #if canImport(FBSDKCoreKit)
        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
        AppEvents.shared.activateApp()
        #endif
    }

    func requestTrackingAuthorizationIfNeeded() {
        guard #available(iOS 14, *) else { return }
        guard shouldRequestTrackingAuthorization else { return }

        ATTrackingManager.requestTrackingAuthorization { status in
            DispatchQueue.main.async {
                UserDefaults.standard.set(true, forKey: self.trackingRequestStateKey)
                print("📊 ATT status: \(status.rawValue)")
            }
        }
    }

    func logPurchase(amount: Decimal, currencyCode: String) {
        #if canImport(FBSDKCoreKit)
        let doubleAmount = NSDecimalNumber(decimal: amount).doubleValue
        AppEvents.shared.logPurchase(amount: doubleAmount, currency: currencyCode)
        #endif
    }

    func logPurchase(amount: Decimal, currencyCode: String, productID: String) {
        #if canImport(FBSDKCoreKit)
        let doubleAmount = NSDecimalNumber(decimal: amount).doubleValue
        let parameters: [AppEvents.ParameterName: Any] = [
            .contentID: productID,
            .contentType: "subscription"
        ]
        AppEvents.shared.logPurchase(amount: doubleAmount, currency: currencyCode, parameters: parameters)
        #endif
    }

    func logOnboardingStarted() {
        logCustomEvent(name: "onboarding_started")
    }

    func logOnboardingStepCompleted(step: String) {
        logCustomEvent(name: "onboarding_step_completed", parameters: ["step": step])
    }

    func logOnboardingCompleted() {
        logCustomEvent(name: "onboarding_completed")
    }

    func logPaywallViewed(source: String) {
        logCustomEvent(name: "paywall_viewed", parameters: ["source": source])
    }

    func logInitiateCheckout(productID: String, amount: Decimal, currencyCode: String) {
        logCustomEvent(
            name: "initiate_checkout",
            parameters: [
                "product_id": productID,
                "value": NSDecimalNumber(decimal: amount),
                "currency": currencyCode
            ]
        )
    }

    private var shouldRequestTrackingAuthorization: Bool {
        let alreadyPrompted = UserDefaults.standard.bool(forKey: trackingRequestStateKey)
        return !alreadyPrompted
    }

    private func logCustomEvent(name: String, parameters: [String: Any] = [:]) {
        #if canImport(FBSDKCoreKit)
        let eventName = AppEvents.Name(name)
        let mappedParameters = Dictionary(
            uniqueKeysWithValues: parameters.map { key, value in
                (AppEvents.ParameterName(key), value)
            }
        )
        AppEvents.shared.logEvent(eventName, parameters: mappedParameters)
        #endif
    }
}
