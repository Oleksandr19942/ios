//
//  SyncLocationView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.10.2025.
//

import SwiftUI

struct SyncLocationView: View {
    @StateObject private var locationManager = LocationManager()
    
    var body: some View {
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
                        locationManager.requestLocation()
                    },
                    onSecondaryAction: {}
                )
                Spacer().frame(height: 24)
            }
            .padding()
            if locationManager.isLoading {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                
                CustomProgressView()
            }
        }
    }
}

#Preview {
    SyncLocationView()
}
