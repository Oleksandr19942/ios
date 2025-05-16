//
//  MedicalRecordsItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct MedicalRecordsItemView: View {
    let closeMenu: (NavigationTo) -> Void
    
    var body: some View {
        Button(action: {
            closeMenu(.medicalRecords)
        }) {
            HStack(spacing: 12) {
                Image(.icMedical)
                Text("Medical Records")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            .padding(.trailing)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MedicalRecordsItemView(closeMenu: { _ in })
}
