//
//  MedicationCardView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.07.2025.
//

import SwiftUI

struct MedicationCardView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    let medication: MedicationInfoType
    let index: Int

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
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(medication.name ?? "-")
                    .customFont(style: TypographyStyle.bodyLMedium)

                Text("\(medication.strength ?? "") \(medication.unit ?? "") · \(medication.frequency ?? "-")")
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.secondary)
            }
            .padding(.leading, 8)
            Spacer()

            Button(action: {
                Task {
                    guard let userID = userViewModel.user?.id else { return }
                    await medicationInfoViewModel.deleteMedicationInfo(userID: userID, at: index)
                }
            }) {
                Image(systemName: "ellipsis")
                    .foregroundColor(.gray)
            }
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
