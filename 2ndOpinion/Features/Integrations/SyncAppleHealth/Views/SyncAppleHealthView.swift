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
    @StateObject private var healthKitManager: HealthKitService
    @State private var showHealthKitAlert = false
    @State private var isAuthorizing = false

    var isFromProfile: Bool
    var onBack: (() -> Void)?
    var onFinish: ((OnboardingStep) -> Void)?
    var onProfileFinish: ((Bool) -> Void)?

    init(
        healthKitManager: HealthKitService = .shared,
        isFromProfile: Bool = false,
        onBack: (() -> Void)? = nil,
        onFinish: ((OnboardingStep) -> Void)? = nil,
        onProfileFinish: ((Bool) -> Void)? = nil
    ) {
        _healthKitManager = StateObject(wrappedValue: healthKitManager)
        self.isFromProfile = isFromProfile
        self.onBack = onBack
        self.onFinish = onFinish
        self.onProfileFinish = onProfileFinish
    }

    var body: some View {
        VStack(spacing: 0) {
            onboardingHeader
            FeatureDescriptionView(
                title: "ConnectAppleHealth".localized,
                subtitle: "AppleHealthAccessInfo".localized
            )
            FeatureIconView(imageName: "apple_health_logo")
            Spacer()
            FeatureActionButtonsView(
                primaryTitle: "connect_apple_health".localized,
                onPrimaryAction: authorizeAppleHealth,
                isPrimaryEnabled: !isAuthorizing
            )
        }
        .navigationBarBackButtonHidden(true)
        .padding(.horizontal, 16)
        .background(Constants.BackgroundBackgroundSecondary)
        .alert(isPresented: $showHealthKitAlert) {
            healthKitAlert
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
        guard !isAuthorizing else { return }
        isAuthorizing = true

        Task { @MainActor in
            defer { isAuthorizing = false }

            // Check if user already completed the permission dialog before.
            await healthKitManager.refreshHealthKitActiveState()
            if healthKitManager.isHealthKitActive {
                navigateAfterAuthorization(granted: true)
                return
            }

            // Show the HealthKit permission sheet. After the dialog completes,
            // isHealthKitActive = true regardless of which types the user picked.
            // Types the user denied simply return empty query results — no alert needed.
            let succeeded = await healthKitManager.requestAuthorization()
            if succeeded {
                navigateAfterAuthorization(granted: true)
            } else {
                // Only reaches here if HealthKit is unavailable or an OS-level error occurred.
                showHealthKitAlert = true
            }
        }
    }

    private func navigateAfterAuthorization(granted: Bool) {
        if granted, healthKitManager.isHealthKitActive {
            let ahvm = appleHealthViewModel
            let uvm = userViewModel
            Task {
                await HealthKitSyncCoordinator.shared.sync(
                    mode: .forced,
                    appleHealthViewModel: ahvm,
                    userViewModel: uvm
                )
            }
        }

        if isFromProfile {
            onProfileFinish?(granted)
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
