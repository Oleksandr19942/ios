//
//  SoapNoteView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteView: View {
    var summeryViewModel: SummeryViewModel
    let summery: SummeryInChat

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(summery.chiefComplaint ?? "SoapNoteFileName".localized)
                .customFont(style: .h3Semi)
            Text(summery.updatedAt?.formattedString() ?? "")
                .customFont(style: .bodyLRegular)
                .foregroundStyle(Color.black.opacity(0.56))
                .padding(.bottom)
        }
        .padding(.top)
        .padding(.horizontal)
    }
}
