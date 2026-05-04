//
//  SoapNoteView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteView: View {
    var summaryViewModel: SummaryViewModel
    let summary: SummeryInChat

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(summary.chiefComplaint ?? "SoapNoteFileName".localized)
                .customFont(style: .h3Semi)
            Text(summary.updatedAt?.formattedString() ?? "")
                .customFont(style: .bodyLRegular)
                .foregroundStyle(Color.black.opacity(0.56))
                .padding(.bottom)
        }
        .padding(.top)
        .padding(.horizontal)
    }
}
