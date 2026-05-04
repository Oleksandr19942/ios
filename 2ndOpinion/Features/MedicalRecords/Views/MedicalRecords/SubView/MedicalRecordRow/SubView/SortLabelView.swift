//
//  SortLabelView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.06.2025.
//

import SwiftUI

struct SortLabelView: View {
    let file: MedicalRecord
    let sortBy: SortOption

    var body: some View {
        switch sortBy {
        case .recordDate:
            if let date = file.createdAt?.foundationDate {
                VStack(spacing: 0) {
                    Text(date, formatter: DateFormatterHelper.dayFormatter)
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(Color(hex: "#999999"))
                    Text(date, formatter: DateFormatterHelper.monthFormatter)
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(Color(hex: "#999999"))
                }
                .padding(.leading)
            }
        case .recordTitle:
            if let firstLetter = file.title?.first?.uppercased() {
                Text(firstLetter)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(Color(hex: "#999999"))
                    .padding(.leading)
            }
        }
    }
}
