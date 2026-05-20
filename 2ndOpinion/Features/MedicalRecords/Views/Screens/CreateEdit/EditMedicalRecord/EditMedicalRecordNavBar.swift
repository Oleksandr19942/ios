//
//  EditMedicalRecordNavBar.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.05.2026.
//

import SwiftUI

struct EditMedicalRecordNavBar: View {
    let isSaveEnabled: Bool
    let onBack: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 8)
            HStack {
                UniversalCircleButton(action: onBack) {
                    Image(.arrowLeft)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
                .padding(.leading, 16)

                Spacer()

                Text("edit_record_title".localized)
                    .customFont(style: .bodyLSemiCustom)

                Spacer()

                UniversalCircleButtonWhite(
                    action: {
                        guard isSaveEnabled else { return }
                        onSave()
                    },
                    size: 44,
                    backgroundColor: isSaveEnabled ? Color.blue43 : Constants.FillsFillsPrimary,
                    hitAreaPadding: 0
                ) {
                    Image(.checkmarkMr)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(isSaveEnabled ? .white : Constants.ForegroundForegroundTertiary)
                }
                .padding(.trailing, 16)
            }
            .frame(height: 44)
        }
    }
}

#Preview {
    EditMedicalRecordNavBar(isSaveEnabled: true, onBack: {}, onSave: {})
}
