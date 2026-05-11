//
//  SyncLocationView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.10.2025.
//

import SwiftUI
import SwiftData
import UIKit

struct SyncLocationView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager: LocationService
    @StateObject private var syncLocationViewModel: SyncLocationViewModel
    @State private var presentedAlert: SyncLocationPresentedAlert?
    @State private var notificationFeedbackGenerator = UINotificationFeedbackGenerator()

    var onBack: (() -> Void)? = nil
    var onFinish: ((OnboardingStep) -> Void)? = nil

    init(
        userViewModel: UserViewModel,
        locationManager: LocationService = LocationService(),
        onBack: (() -> Void)? = nil,
        onFinish: ((OnboardingStep) -> Void)? = nil
    ) {
        _locationManager = StateObject(wrappedValue: locationManager)
        _syncLocationViewModel = StateObject(wrappedValue: SyncLocationViewModel(userViewModel: userViewModel))
        self.onBack = onBack
        self.onFinish = onFinish
    }

    private var isLoading: Bool {
        locationManager.isLoading || syncLocationViewModel.isUpdating
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                onboardingHeader
                FeatureDescriptionView(
                    title: "Discover local care".localized,
                    subtitle: "Share your location subtitle".localized
                )
                Spacer()
                FeatureIconView(imageName: "location_logo")
                Spacer()
                FeatureActionButtonsView(
                    primaryTitle: "Share location".localized,
                    onPrimaryAction: shareLocation,
                    isPrimaryEnabled: !isLoading
                )
            }
            .navigationBarBackButtonHidden(true)
            .padding(.horizontal, 16)

            if isLoading {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                CustomProgressView()
            }
        }
        .background(Constants.BackgroundBackgroundSecondary)
        .onChange(of: locationManager.accessDeniedSignal) { _, _ in
            presentedAlert = .accessDenied
        }
        .onChange(of: locationManager.locationResolutionFailedSignal) { _, _ in
            presentedAlert = .locationResolutionFailed
        }
        .alert(item: $presentedAlert) { alert in
            switch alert {
            case .accessDenied:
                Alert(
                    title: Text("LocationAccessDeniedTitle".localized),
                    message: Text("LocationAccessDeniedMessage".localized),
                    primaryButton: .default(Text("GoToSettings".localized), action: openAppSettings),
                    secondaryButton: .cancel(Text("Cancel".localized))
                )
            case .locationResolutionFailed:
                Alert(
                    title: Text("LocationResolutionFailedTitle".localized),
                    message: Text("LocationResolutionFailedMessage".localized),
                    dismissButton: .default(Text("OK".localized))
                )
            case .profileUpdateFailed(_, let message):
                Alert(
                    title: Text("Something went wrong".localized),
                    message: Text(message),
                    dismissButton: .default(Text("OK".localized))
                )
            }
        }
    }

    @ViewBuilder
    private var onboardingHeader: some View {
        if onBack != nil || onFinish != nil {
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
                    UniversalWidthCircleButton(action: skipAction) {
                        Text("Skip".localized)
                            .font(.system(size: 15, weight: .medium))
                    }
                }
            }
            .padding(.top, 16)
        }
    }

    private func shareLocation() {
        guard !isLoading else { return }

        notificationFeedbackGenerator.prepare()

        let onFinishAction = onFinish
        let dismissAction = dismiss
        let viewModel = syncLocationViewModel
        let service = locationManager
        let feedbackGenerator = notificationFeedbackGenerator

        service.onLocationUpdated = { [weak viewModel] loc, city, country, zip in
            Task { @MainActor in
                defer {
                    service.onLocationUpdated = nil
                }
                guard let viewModel else { return }
                let success = await viewModel.updateUserLocation(
                    city: city,
                    country: country,
                    zip: zip,
                    latitude: loc.coordinate.latitude,
                    longitude: loc.coordinate.longitude
                )
                if success {
                    feedbackGenerator.notificationOccurred(.success)
                    if let onFinishAction {
                        onFinishAction(.location)
                    } else {
                        dismissAction()
                    }
                } else {
                    let message = viewModel.errorMessage
                        ?? "An error occurred during processing. Please try again.".localized
                    presentedAlert = .profileUpdateFailed(id: UUID(), message: message)
                }
            }
        }
        service.requestLocation()
    }

    private func skipAction() {
        if let onFinish {
            onFinish(.location)
        } else {
            dismiss()
        }
    }

    private func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Previews

#Preview("Onboarding") {
    let container = UserDataModelContainer(inMemory: true).container
    let networkMonitor = NetworkMonitor()
    let chatViewModel = ChatViewModel(modelContext: container.mainContext, networkMonitor: networkMonitor)
    let userViewModel = UserViewModel(
        userRepository: MockUserRepository(),
        chatViewModel: chatViewModel,
        networkMonitor: networkMonitor
    )
    userViewModel.user = UserDataModel(
        id: "preview-location-onboarding",
        displayName: "",
        firstName: "",
        lastName: "",
        gender: "",
        birthday: ""
    )

    return NavigationStack {
        SyncLocationView(
            userViewModel: userViewModel,
            onBack: {},
            onFinish: { _ in }
        )
    }
    .modelContainer(container)
    .environment(networkMonitor)
}
