//
//  SubscriptionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//

import SwiftUI
import StoreKit

struct SubscriptionView: View {
    @StateObject var subscriptionViewModel = SubscriptionViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showErrorAlert = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Choose Your Plan")
                .font(.title)
                .bold()
            
            if subscriptionViewModel.isLoading {
                ProgressView()
                    .padding()
            } else {
                ForEach(subscriptionViewModel.products, id: \.id) { product in
                    Button {
                        Task {
                            await subscriptionViewModel.purchase(product: product)
                            if subscriptionViewModel.errorMessage != nil {
                                showErrorAlert = true
                            }
                        }
                    } label: {
                        HStack {
                            Text(product.displayName)
                            Spacer()
                            Text(product.displayPrice)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
            }
            
            if subscriptionViewModel.isPremiumUser {
                if let date = subscriptionViewModel.expirationDate {
                    Text("Your subscription ends on \(date.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                if let days = subscriptionViewModel.remainingDays {
                    Text("Remaining: \(days) days")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Image(systemName: "crown.fill")
                    .font(.largeTitle)
                    .foregroundColor(.yellow)
                
                Button("Manage Subscription") {
                    subscriptionViewModel.openManageSubscriptions()
                }
                .padding(.top, 8)
            }
            
            Button("Restore Purchases") {
                Task {
                    await subscriptionViewModel.restorePurchases()
                    if subscriptionViewModel.errorMessage != nil {
                        showErrorAlert = true
                    }
                }
            }
            .padding(.top, 16)
            
            Button("Close") {
                dismiss()
            }
            .padding(.top)
        }
        .padding()
        .onAppear {
            Task {
                await subscriptionViewModel.loadCachedStatus()
            }
        }
        .alert("Error", isPresented: $showErrorAlert, presenting: subscriptionViewModel.errorMessage) { error in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error)
        }
    }
}
