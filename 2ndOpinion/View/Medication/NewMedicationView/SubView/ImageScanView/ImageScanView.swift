//
//  ImageScanView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.07.2025.
//


import SwiftUI

struct ImageScanView: View {
    @ObservedObject var medicationInfoViewModel: MedicationInfoViewModel

    var body: some View {
        if medicationInfoViewModel.isUploadingImage,
           let imageURL = medicationInfoViewModel.imageURL {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Spacer()

                ZStack {
                    S3ImageView(fileUrl: imageURL, isFullScreen: false, maxWidth: 240, maxHeight: 240)
                        .clipShape(RoundedRectangle(cornerRadius: 24))

                    if medicationInfoViewModel.isLoadingFetchInfo {
                        ScanLightEffect(height: 240)
                            .frame(width: 240, height: 240)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                    }
                }

                VStack(spacing: 4) {
                    Text("Just a moment!".localized)
                        .customFont(style: TypographyStyle.bodyMMedium)

                    Text("Your image is being scanned.".localized)
                        .customFont(style: TypographyStyle.bodyMMedium)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
