//
//  EmptyStateSummaryView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.08.2025.
//

import SwiftUI

struct EmptyStateSummaryView: View {
    var body: some View {
        VStack {
            Spacer()
            Text("No summaries available".localized)
                .customFont(style: TypographyStyle.h3Semi)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
