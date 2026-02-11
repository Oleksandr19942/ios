//
//  MedicationCardView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.07.2025.
//

import SwiftUI

struct MedicationCardView: View {
    let medication: Medication
    var onMenuTapped: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 6) {
            if let imageUrl = medication.url {
                S3ImageView(fileUrl: imageUrl, isFullScreen: false)
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                Image("medicalImage")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(medication.name ?? "-")
                    .customFont(style: .bodyLMedium)

                Text("\(medication.strength ?? "") \(medication.unit ?? "") · \(medication.frequency ?? "-")")
                    .customFont(style: .bodyMRegular)
                    .foregroundColor(Color.black.opacity(0.56))
            }
            .padding(.leading, 8)
            Spacer()

            Image(.arrowRight)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
            
        }
        .frame(height: 64)
        .padding(.horizontal, 16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.grey224, lineWidth: 1)
        )
    }
}
