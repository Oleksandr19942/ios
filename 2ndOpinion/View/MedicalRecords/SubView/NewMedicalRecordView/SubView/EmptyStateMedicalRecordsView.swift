//
//  EmptyStateMedicalRecordsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.06.2025.
//

import SwiftUI

struct EmptyStateMedicalRecordsView: View {
    var searchText: String

    var body: some View {
        VStack {
            Spacer()
            Text(searchText.isEmpty ? "No health records added." : "No results found for your search.")
                .customFont(style: TypographyStyle.h3Semi)
                .foregroundColor(.gray)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview("EmptyStateView – Empty Search") {
    EmptyStateMedicalRecordsView(searchText: "")
}

#Preview("EmptyStateView – Search Active") {
    EmptyStateMedicalRecordsView(searchText: "cardio")
}
