//
//  SubscriptionViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//

import Foundation
import StoreKit
import UIKit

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

    // MARK: - Constants
    enum ProductID {
        static let monthly = "monthly_999"
        static let yearly = "yearly_2599"
    }

    private let monthlyID = ProductID.monthly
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
            products = try await Product.products(for: [monthlyID, yearlyID])
            print("Loaded products: \(products.map { $0.id })")
        } catch {
            errorMessage = "Failed to load products: \(error.localizedDescription)"
            showErrorAlert = true
            print("Load products error: \(errorMessage ?? "unknown")")
        }
    }

    func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result,
               transaction.productID == monthlyID || transaction.productID == yearlyID {
                print("Transaction update received: \(transaction.productID)")
                await checkSubscriptionStatus()
                await transaction.finish()
            }
        }
    }

    func checkSubscriptionStatus() async {
        print("Checking subscription status...")
        do {
            var foundActiveSubscription = false
            for await result in Transaction.currentEntitlements {
                guard case .verified(let transaction) = result else {
                    print("Unverified transaction skipped")
                    continue
                }
                print("Verified transaction: \(transaction.productID), expiration: \(transaction.expirationDate?.description ?? "none")")
                if transaction.productID == monthlyID || transaction.productID == yearlyID {
                    if let expiration = transaction.expirationDate, expiration > Date() {
                        foundActiveSubscription = true
                        isPremiumUser = true
                        expirationDate = expiration
                        subscriptionStatus = await transaction.subscriptionStatus
                        remainingDays = Calendar.current.dateComponents([.day], from: Date(), to: expiration).day
                        print("Remaining days: \(remainingDays ?? 0)")
                    }
                    break
                }
            }
            if !foundActiveSubscription {
                print("No active subscription found")
                isPremiumUser = false
                expirationDate = nil
                subscriptionStatus = nil
                remainingDays = nil
            }
            UserDefaults.standard.set(isPremiumUser, forKey: userDefaultsKey)
        } catch {
            errorMessage = "Subscription check failed: \(error.localizedDescription)"
            showErrorAlert = true
            print("Subscription check error: \(errorMessage ?? "unknown")")
        }
    }

    func purchase(product: Product) async {
        print("Attempting purchase for product: \(product.id)")
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await product.purchase()
            print("Purchase result: \(result)")
            switch result {
            case .success(let verificationResult):
                switch verificationResult {
                case .verified(let transaction):
                    print("Purchase verified: \(transaction.productID)")
                    await checkSubscriptionStatus()
                    await transaction.finish()
                case .unverified(_, let error):
                    errorMessage = "Transaction unverified: \(error.localizedDescription)"
                    showErrorAlert = true
                    print("Unverified error: \(errorMessage ?? "unknown")")
                }
            case .userCancelled:
                print("Purchase cancelled by user")
            case .pending:
                errorMessage = "Purchase is pending approval"
                showErrorAlert = true
                print("Purchase pending")
            @unknown default:
                print("Unknown purchase result")
            }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
            showErrorAlert = true
            print("Purchase error: \(errorMessage ?? "unknown")")
        }
    }

    func restorePurchases() async {
        print("Restoring purchases...")
        isLoading = true
        defer { isLoading = false }
        do {
            try await AppStore.sync()
            print("AppStore sync completed")
            await checkSubscriptionStatus()
        } catch {
            errorMessage = "Restore failed: \(error.localizedDescription)"
            showErrorAlert = true
            print("Restore error: \(errorMessage ?? "unknown")")
        }
    }

    func loadCachedStatus() async {
        isPremiumUser = UserDefaults.standard.bool(forKey: userDefaultsKey)
        print("Loaded cached status: isPremiumUser = \(isPremiumUser)")
    }

    func openManageSubscriptions() {
        guard let url = URL(string: "https://apps.apple.com/account/subscriptions") else {
            print("Invalid subscriptions URL")
            return
        }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            print("Opening subscriptions URL")
        } else {
            errorMessage = "Unable to open subscriptions page"
            showErrorAlert = true
            print("Failed to open subscriptions URL")
        }
    }
}
