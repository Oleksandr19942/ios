//
//  SyncAppleHealthView.swift
//  2ndOpinion
//
//  Created by work on 04.07.2024.
//

import SwiftUI

struct SyncAppleHealthView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject var healthKitManager = HealthKitManager.shared
    @State private var navigateToAccountProfile = false
    @State private var showHealthKitAlert = false

    var isFromProfile: Bool = false
    var onFinish: ((Bool) -> Void)? = nil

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
        .fullScreenCover(isPresented: $navigateToAccountProfile) {
            if let user = userViewModel.user {
                AccountProfileView(user: user)
            }
        }
        .alert(isPresented: $showHealthKitAlert) {
            healthKitAlert
        }
    }

    private func authorizeAppleHealth() {
        print("🔄 Checking HealthKit authorization status...")

        if healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) {
            print("✅ HealthKit access already granted.")
            proceedAfterAuthorization(success: true)
            return
        }

        healthKitManager.requestAuthorization { success in
            DispatchQueue.main.async {
                if success, self.healthKitManager.isHealthDataAuthorized(for: self.healthKitManager.allTypes) {
                    print("✅ Authorization successful.")
                    self.proceedAfterAuthorization(success: true)
                } else {
                    print("❌ Authorization failed or partial.")
                    self.showHealthKitAlert = true
                }
            }
        }
    }

    private func proceedAfterAuthorization(success: Bool) {
        onFinish?(success)
        if isFromProfile {
            dismiss()
        } else {
            navigateToAccountProfile = true
        }
    }

    private func skipAction() {
        onFinish?(false)
        if isFromProfile {
            dismiss()
        } else {
            navigateToAccountProfile = true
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
