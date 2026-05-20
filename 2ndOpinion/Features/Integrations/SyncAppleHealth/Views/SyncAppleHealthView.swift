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
    @State private var isLoading = false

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
                isPrimaryEnabled: !isLoading
            )
        }
        .navigationBarBackButtonHidden(true)
        .padding(.horizontal, 16)
        .background(Constants.BackgroundBackgroundSecondary)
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
        guard !isLoading else { return }

        Task { @MainActor in
            isLoading = true
            defer { isLoading = false }

            if healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) {
                healthKitManager.isHealthKitActive = true
                await finishConnectionAfterAuthorized(userGrantedAccess: true)
                return
            }

            let requestSucceeded = await healthKitManager.requestAuthorization()
            let fullyAuthorized = healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)

            if requestSucceeded && fullyAuthorized {
                print("✅ Authorization successful.")
                await finishConnectionAfterAuthorized(userGrantedAccess: true)
            } else {
                print("❌ Authorization failed or partial.")
                showHealthKitAlert = true
            }
        }
    }

    private func finishConnectionAfterAuthorized(userGrantedAccess: Bool) async {
        if userGrantedAccess, healthKitManager.isHealthKitActive {
            await appleHealthViewModel.syncHealthKitDataFromDevice()
            await HealthKitSyncService.shared.updateAllFromHealthKit(
                healthKitWeight: Double(healthKitManager.weight),
                healthKitHeight: Double(healthKitManager.height),
                healthKitDateOfBirth: healthKitManager.dateOfBirth,
                healthKitGender: healthKitManager.biologicalSex,
                healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
                healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
                sleepHoursToday: healthKitManager.sleepLevel.description,
                bloodType: healthKitManager.bloodType,
                isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                isConnected: healthKitManager.isHealthKitActive,
                userViewModel: userViewModel
            )
        }

        if isFromProfile {
            onProfileFinish?(userGrantedAccess)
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
