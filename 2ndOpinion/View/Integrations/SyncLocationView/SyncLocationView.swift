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
    @StateObject private var locationManager = LocationManager()
    @StateObject private var syncLocationViewModel: SyncLocationViewModel
    var onFinish: ((OnboardingStep) -> Void)? = nil

    init(userViewModel: UserViewModel, onFinish: ((OnboardingStep) -> Void)? = nil) {
         _syncLocationViewModel = StateObject(wrappedValue: SyncLocationViewModel(userViewModel: userViewModel))
         self.onFinish = onFinish
     }

    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    Spacer()
                    FeatureIconView(imageName: "location_logo")
                    FeatureDescriptionView(
                        title: "Discover local care".localized,
                        subtitle: "Share your location subtitle".localized
                    )
                    Spacer()
                    FeatureActionButtonsView(
                        primaryTitle: "Share location".localized,
                        secondaryTitle: "SkipForNow".localized,
                        onPrimaryAction: {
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
                        },
                        onSecondaryAction: {
                            if let onFinish {
                                onFinish(.location)
                            } else {
                                dismiss()
                            }
                        }
                    )
                    Spacer().frame(height: 24)
                }
                .navigationBarBackButtonHidden(true)
                .padding()

                if locationManager.isLoading || syncLocationViewModel.isUpdating {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    CustomProgressView()
                }
            }
        }
    }
}

