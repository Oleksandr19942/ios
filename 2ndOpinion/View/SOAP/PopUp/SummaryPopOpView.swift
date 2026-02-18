//
//  SummaryPopOpView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.10.2025.
//

import SwiftUI

struct SummaryPopOpView: View {
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    let style: StyleSummaryPopOpView
    @Binding var isShown: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(.icPopUp)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)

                Text(style.title)
                    .customFont(style: .bodyLMedium)
                    .foregroundColor(.white)
                    .cornerRadius(8)

                Spacer()

                Button {
                    withAnimation {
                        switch style {
                        case .information:
                            summeryViewModel.dismissSummaryInformationPopup()
                        case .unavailable, .editSummary, .aggravatingFactorsInfo, .relievingFactorsInfo:
                            isShown = false
                        }
                    }
                } label: {
                    Image(.icClosePopUp)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }

            Text(style.message)
                .customFont(style: .bodyLRegular)
                .foregroundColor(Color.white.opacity(0.56))
                .multilineTextAlignment(.leading)
                .padding(.leading, 32)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: style.height)
        .background(Color(.backgroundPopUP))
        .cornerRadius(16)
        .padding(.horizontal, (style == .aggravatingFactorsInfo || style == .relievingFactorsInfo) ? 0 : 16)
        .padding(
            .bottom,
            style == .information
                ? 60
                : ((style == .editSummary || style == .aggravatingFactorsInfo || style == .relievingFactorsInfo) ? 0 : 80)
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        SummaryPopOpView(style: .unavailable, isShown: .constant(true))
        SummaryPopOpView(style: .information, isShown: .constant(true))
    }
}

