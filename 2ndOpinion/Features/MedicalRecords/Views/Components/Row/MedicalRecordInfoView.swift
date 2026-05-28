//
//  MedicalRecordInfoView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.06.2025.
//

import SwiftUI

struct MedicalRecordInfoView: View {
    let file: MedicalRecord
    var displayTitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(displayTitle ?? file.title ?? "")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Constants.ForegroundForegroundPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
            
            
            Text(DateFormatterHelper.formattedDateDayMonthYear(file.createdAt?.foundationDate))
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(Constants.ForegroundForegroundSecondary)
        }
        .padding(.leading, 16)
    }
}
