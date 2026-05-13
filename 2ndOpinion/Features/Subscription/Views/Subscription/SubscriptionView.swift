//
//  SubscriptionSheetView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct SubscriptionView: View {
    @Binding var showSheet: Bool
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel

    var onBack: (() -> Void)? = nil
    var onFinish: ((OnboardingStep) -> Void)? = nil

    private var isOnboarding: Bool { onBack != nil || onFinish != nil }

    var body: some View {
        ZStack {
            VStack {
                if isOnboarding {
                    onboardingHeader
                } else {
                    SubscriptionHeaderView(showSheet: $showSheet)
                }
                ProHeaderView()
                SubscriptionFeaturesSectionView()
                Spacer()
                VStack() {
                    SubscriptionButtonView()
                    SubscriptionLinksView()
                }
                .frame(maxWidth: .infinity, minHeight: 70)
                .padding(.top, 16)
                .padding(.bottom, 12)
                .padding(.horizontal, 16)
                .background(Color(hex: "#F5F5F5").opacity(0.7).blur(radius: 4))
            }
            .background(Color(hex: "#F6F6F6").ignoresSafeArea())
            .onChange(of: subscriptionViewModel.isPremiumUser) { isPremium in
                guard isPremium else { return }
                if isOnboarding {
                    // TODO: Restore .subscription when subscription onboarding step returns.
                    onFinish?(.chat)
                } else {
                    showSheet = false
                }
            }

            if subscriptionViewModel.isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                CustomProgressView()
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            MetaAnalyticsService.shared.logPaywallViewed(source: "subscription_sheet")
        }
    }

    @ViewBuilder
    private var onboardingHeader: some View {
        HStack {
            if let onBack {
                UniversalCircleButton(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                }
            } else {
                Color.clear
                    .frame(width: 44, height: 44)
            }
            Spacer()
            if onFinish != nil {
                UniversalWidthCircleButton(action: {
                    // TODO: Restore .subscription when subscription onboarding step returns.
                    onFinish?(.chat)
                }) {
                    Text("Skip".localized)
                        .font(.system(size: 15, weight: .medium))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
}

#Preview {
    SubscriptionView(showSheet: .constant(true))
}
