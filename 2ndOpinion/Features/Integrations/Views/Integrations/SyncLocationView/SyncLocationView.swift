//
//  SyncLocationView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.10.2025.
//

import SwiftUI

struct SyncLocationView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager = LocationService()
    @StateObject private var syncLocationViewModel: SyncLocationViewModel

    var onBack: (() -> Void)? = nil
    var onFinish: ((OnboardingStep) -> Void)? = nil

    init(
        userViewModel: UserViewModel,
        onBack: (() -> Void)? = nil,
        onFinish: ((OnboardingStep) -> Void)? = nil
    ) {
        _syncLocationViewModel = StateObject(wrappedValue: SyncLocationViewModel(userViewModel: userViewModel))
        self.onBack = onBack
        self.onFinish = onFinish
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
                    onPrimaryAction: shareLocation
                )
            }
            .navigationBarBackButtonHidden(true)
            .padding(.horizontal, 16)

            if locationManager.isLoading || syncLocationViewModel.isUpdating {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                CustomProgressView()
            }
        }
        .background(Color.background)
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

    private func shareLocation() {
        locationManager.onLocationUpdated = { loc, city, country, zip in
            Task { @MainActor in
                await syncLocationViewModel.updateUserLocation(
                    city: city,
                    country: country,
                    zip: zip,
                    latitude: loc.coordinate.latitude,
                    longitude: loc.coordinate.longitude
                )
                if onFinish == nil { dismiss() }
            }
            onFinish?(.location)
        }
        locationManager.requestLocation()
    }

    private func skipAction() {
        if let onFinish {
            onFinish(.location)
        } else {
            dismiss()
        }
    }
}

