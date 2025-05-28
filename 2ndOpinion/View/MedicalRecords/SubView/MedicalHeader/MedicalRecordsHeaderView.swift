//
//  MedicalRecordsHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.02.2025.
//

import SwiftUI

struct MedicalRecordsHeaderView: View {
    @Binding var openMedecalRecordsView: Bool
    var action: (() -> Void)? = nil
    var openSideBar: (() -> Void)?
    
    var body: some View {
        HStack {
            BackButtonView(
                dismiss: { openMedecalRecordsView = false },
                openSideBar: openSideBar,
                showText: false
            )
            Spacer()
            Button(action: {
                action?()
            }) {
                Image(.addMedicalRecordBlue)
                    .padding(.trailing)
            }
        }
        .overlay(
            Text("Medical Records")
                .customFont(style: TypographyStyle.buttonL)
                .frame(maxWidth: .infinity, alignment: .center)
        )
        .padding(.top, 8)
    }
}

#Preview {
    MedicalRecordsHeaderView( openMedecalRecordsView: .constant(true), action: { })
}
