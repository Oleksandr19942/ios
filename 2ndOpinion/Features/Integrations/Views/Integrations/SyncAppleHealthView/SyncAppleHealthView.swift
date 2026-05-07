//
//  SyncAppleHealthView.swift
//  2ndOpinion
//
//  Created by work on 04.07.2024.
//

import SwiftUI

struct SyncAppleHealthView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var appleHealthViewModel: AppleHealthViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject var healthKitManager = HealthKitService.shared
    @State private var showHealthKitAlert = false
    @State private var isLoading = false

    var isFromProfile: Bool = false
    var onBack: (() -> Void)? = nil
    var onFinish: ((OnboardingStep) -> Void)? = nil
    var onProfileFinish: ((Bool) -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            onboardingHeader
            FeatureDescriptionView(
                title: "ConnectAppleHealth".localized,
                subtitle: "AppleHealthAccessInfo".localized
            )
            Spacer()
            FeatureIconView(imageName: "apple_health_logo")
            Spacer()
            FeatureActionButtonsView(
                primaryTitle: "connect_apple_health".localized,
                onPrimaryAction: authorizeAppleHealth
            )
        }
        .navigationBarBackButtonHidden(true)
        .padding(.horizontal, 16)
        .background(Color.background)
        .alert(isPresented: $showHealthKitAlert) {
            healthKitAlert
        }
        .overlay {
            if isLoading {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    CustomProgressView()
                }
            }
        }
    }

    @ViewBuilder
    private var onboardingHeader: some View {
        if !isFromProfile {
            HStack {
                if let onBack {
                    UniversalCircleButton(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                Spacer()
                UniversalWidthCircleButton(action: skipAction) {
                    Text("Skip".localized)
                        .font(.system(size: 15, weight: .medium))
                }
            }
            .padding(.top, 16)
        }
    }

    private func authorizeAppleHealth() {
        isLoading = true

        if healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) {
            proceedAfterAuthorization(success: true)
            return
        }

        Task {
            let success = await healthKitManager.requestAuthorization()
            await MainActor.run {
                if success, self.healthKitManager.isHealthDataAuthorized(for: self.healthKitManager.allTypes) {
                    print("✅ Authorization successful.")
                    self.proceedAfterAuthorization(success: true)
                } else {
                    print("❌ Authorization failed or partial.")
                    self.isLoading = false
                    self.showHealthKitAlert = true
                }
            }
        }
    }

    private func proceedAfterAuthorization(success: Bool) {
        if success, healthKitManager.isHealthKitActive {
            Task { @MainActor in
                await appleHealthViewModel.saveAppleHealthOnLaunch()
            }
        }
        isLoading = false
        if isFromProfile {
            onProfileFinish?(success)
            dismiss()
        } else {
            onFinish?(.appleHealth)
        }
    }

    private func skipAction() {
        if isFromProfile {
            onProfileFinish?(false)
            dismiss()
        } else {
            onFinish?(.appleHealth)
        }
    }

    private var healthKitAlert: Alert {
        Alert(
            title: Text("HealthDataAccessTitle".localized),
            message: Text("HealthDataAccessMessage".localized),
            primaryButton: .default(Text("GoToSettings".localized)) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            },
            secondaryButton: .cancel()
        )
    }
}

#Preview {
    SyncAppleHealthView()
}
