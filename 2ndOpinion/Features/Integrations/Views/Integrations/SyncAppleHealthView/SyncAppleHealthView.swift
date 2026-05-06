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

    var isFromProfile: Bool = false
    var onFinish: ((OnboardingStep) -> Void)? = nil
    var onProfileFinish: ((Bool) -> Void)? = nil
    
    @State private var isLoading = false

    var body: some View {
        VStack {
            Spacer()
            FeatureIconView(imageName: "apple_health_logo")
            FeatureDescriptionView(
                title: "ConnectAppleHealth".localized,
                subtitle: "AppleHealthAccessInfo".localized
            )
            Spacer()
            FeatureActionButtonsView(
                primaryTitle: "connect_apple_health".localized,
                secondaryTitle: "SkipForNow".localized,
                onPrimaryAction: authorizeAppleHealth,
                onSecondaryAction: skipAction
            )
            Spacer().frame(height: 24)
        }
        .navigationBarBackButtonHidden(true)
        .padding()
        .alert(isPresented: $showHealthKitAlert) {
            healthKitAlert
        }
        .overlay {
            if isFromProfile, isLoading {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    CustomProgressView()
                }
            }
        }

    }

    private func authorizeAppleHealth() {
        if isFromProfile {
            isLoading = true
        }

        if healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) {
            healthKitManager.isHealthKitActive = true
            proceedAfterAuthorization(success: true)
            return
        }

        Task {
            let success = await healthKitManager.requestAuthorization()
            DispatchQueue.main.async {
                if success, self.healthKitManager.isHealthDataAuthorized(for: self.healthKitManager.allTypes) {
                    print("✅ Authorization successful.")
                    self.healthKitManager.isHealthKitActive = true
                    self.proceedAfterAuthorization(success: true)
                } else {
                    print("❌ Authorization failed or partial.")
                    self.healthKitManager.isHealthKitActive = false
                    self.isLoading = false
                    self.showHealthKitAlert = true
                }
            }
        }
    }

    private func proceedAfterAuthorization(success: Bool) {
        if success,
           healthKitManager.isHealthKitActive,
           let userId = userViewModel.user?.id {

            Task { @MainActor in
                await appleHealthViewModel.saveAppleHealth()
            }
        }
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
