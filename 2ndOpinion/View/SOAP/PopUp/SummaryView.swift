//
//  SummaryView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.10.2025.
//

import SwiftUI

enum StyleSummaryPopOpView {
    case unavailable
    case information

    var title: String {
        switch self {
        case .unavailable:
            return "Summary unavailable".localized
        case .information:
            return "Information for summary".localized
        }
    }

    var message: String {
        switch self {
        case .unavailable:
            return "To generate a summary, please start a conversation and share your complaints.".localized
        case .information:
            return "Select the messages you’d like to include in your summary.".localized
        }
    }

    var height: CGFloat {
        switch self {
        case .unavailable:
            return 118
        case .information:
            return 98
        }
    }
}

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
                        if style == .information {
                            summeryViewModel.dismissSummaryInformationPopup()
                        } else {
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
        .padding(.horizontal)
        .padding(.bottom, style == .information ? 60 : 80)
    }
}

#Preview {
    VStack(spacing: 16) {
        SummaryPopOpView(style: .unavailable, isShown: .constant(true))
        SummaryPopOpView(style: .information, isShown: .constant(true))
    }
}

