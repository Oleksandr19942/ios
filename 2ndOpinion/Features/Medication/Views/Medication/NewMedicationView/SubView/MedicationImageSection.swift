//
//  MedicationImageSection.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.07.2025.
//

import SwiftUI

struct MedicationImageSection: View {
    @Binding var imageURL: String?
    let isViewMode: Bool
    let onScanTapped: () -> Void

    var body: some View {
        if !(isViewMode && (imageURL ?? "").isEmpty) {
            ZStack {
                if let url = imageURL, !url.isEmpty {
                    S3ImageView(fileUrl: url, isFullScreen: false)
                        .frame(width: 96, height: 96)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                } else if !isViewMode {
                    ImageTextButtonRow(text: "Scan packaging".localized, imageName: "scan", action: onScanTapped)
                }
            }
            .padding(.top)
        }
    }
}
