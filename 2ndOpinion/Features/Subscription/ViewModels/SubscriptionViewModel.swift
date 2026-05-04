//
//  SubscriptionViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//

import Foundation
import StoreKit
import UIKit
import Amplify
import FirebaseCrashlytics

@MainActor
class SubscriptionViewModel: ObservableObject {
    @Published var isPremiumUser = false
    @Published var subscriptionStatus: Product.SubscriptionInfo.Status?
    @Published var remainingDays: Int?
    @Published var expirationDate: Date?
    @Published var products: [Product] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var showErrorAlert = false
    @Published var showSubscriptionSheet = false

    // MARK: - Constants
    enum ProductID {
        static let yearly = "com.2ndopinion.basicsubscription"
    }

    private let yearlyID = ProductID.yearly
    private let userDefaultsKey = "isPremiumUser"

    // MARK: - Initialization
    init() {
        Task {
            await loadProducts()
            await loadCachedStatus()
            await checkSubscriptionStatus()
            await listenForTransactions()
        }
    }

    // MARK: - Public Methods
    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            products = try await Product.products(for: [yearlyID])
            if products.isEmpty {
                errorMessage = "No subscriptions available at this time."
                showErrorAlert = true
            } else {
                print("✅ Loaded products: \(products.map { $0.id })")
            }
        } catch {
            errorMessage = "Failed to load products: \(error.localizedDescription)"
            showErrorAlert = true
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in loadProducts(): \(error.localizedDescription)")
        }
    }

    func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result,
               transaction.productID == yearlyID {
                await handleVerifiedTransaction(transaction)
                await transaction.finish()
            }
        }
    }

    func checkSubscriptionStatus() async {
        do {
            var foundActiveSubscription = false
            for await result in Transaction.currentEntitlements {
                guard case .verified(let transaction) = result else {
                    continue
                }
                if transaction.productID == yearlyID {
                    foundActiveSubscription = true
                    await handleVerifiedTransaction(transaction)
                    break
                }
            }

            if !foundActiveSubscription {
                isPremiumUser = false
                expirationDate = nil
                subscriptionStatus = nil
                remainingDays = nil
            }

            UserDefaults.standard.set(isPremiumUser, forKey: userDefaultsKey)

        } catch {
            errorMessage = "Subscription check failed: \(error.localizedDescription)"
            showErrorAlert = true
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in checkSubscriptionStatus(): \(error.localizedDescription)")
        }
    }

    func purchase(product: Product) async {
        guard !products.isEmpty else {
            errorMessage = "Product not available."
            showErrorAlert = true
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verificationResult):
                switch verificationResult {
                case .verified(let transaction):
                    await handleVerifiedTransaction(transaction)
                    logPurchaseEvent(for: product)
                    await transaction.finish()
                case .unverified(_, let error):
                    errorMessage = "Transaction unverified: \(error.localizedDescription)"
                    showErrorAlert = true
                }
            case .userCancelled:
                print("🚫 Purchase cancelled by user")
            case .pending:
                errorMessage = "Purchase is pending approval"
                showErrorAlert = true
                print("⏳ Purchase pending")
            @unknown default:
                print("❓ Unknown purchase result")
            }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
            showErrorAlert = true
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in purchase(): \(error.localizedDescription)")
        }
    }

    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await AppStore.sync()
            await checkSubscriptionStatus()
        } catch {
            errorMessage = "Restore failed: \(error.localizedDescription)"
            showErrorAlert = true
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in restorePurchases(): \(error.localizedDescription)")
        }
    }

    func loadCachedStatus() async {
        isPremiumUser = UserDefaults.standard.bool(forKey: userDefaultsKey)
    }

    func openManageSubscriptions() {
        guard let url = URL(string: "https://apps.apple.com/account/subscriptions") else {
            print("❌ Invalid subscriptions URL")
            return
        }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            print("🌐 Opening subscriptions URL")
        } else {
            errorMessage = "Unable to open subscriptions page"
            showErrorAlert = true
            print("❌ Failed to open subscriptions URL")
        }
    }

    // MARK: - Private
    private func handleVerifiedTransaction(_ transaction: Transaction) async {

        if let expiration = transaction.expirationDate, expiration > Date() {
            isPremiumUser = true
            expirationDate = expiration
            remainingDays = Calendar.current.dateComponents([.day], from: Date(), to: expiration).day
            subscriptionStatus = await transaction.subscriptionStatus

            let subscriptionId = String(transaction.originalID)
            await sendSubscriptionIdToBackend(subscriptionId)
        } else {
            isPremiumUser = false
            expirationDate = nil
            subscriptionStatus = nil
            remainingDays = nil
        }

        UserDefaults.standard.set(isPremiumUser, forKey: userDefaultsKey)
    }

    
    func sendSubscriptionIdToBackend(_ subscriptionId: String) async {
        do {
            let request = GraphQLRequest<String>(
                document: """
                mutation SetSubscriptionId($subscriptionId: String!) {
                    setSubscriptionId(subscriptionId: $subscriptionId)
                }
                """,
                variables: ["subscriptionId": subscriptionId],
                responseType: String.self
            )

            let result = try await Amplify.API.mutate(request: request)
            print("✅ setSubscriptionId success: \(result)")
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in sendSubscriptionIdToBackend(): \(error.localizedDescription)")
        }
    }

    private func logPurchaseEvent(for product: Product) {
        guard let currencyCode = product.priceFormatStyle.locale.currency?.identifier else {
            return
        }
        MetaAnalyticsService.shared.logPurchase(
            amount: product.price,
            currencyCode: currencyCode,
            productID: product.id
        )
    }
}
