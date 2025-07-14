//
//  MedicationMenuRowView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct MedicationMenuRowView: View {
    let title: String
    let imageName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(.black)
                Spacer()
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            .padding(.horizontal, 16)
            .frame(height: 44)
        }
    }
}

#Preview {
    MedicationMenuRowView(title: "Test", imageName: "scan", action: { })
}
