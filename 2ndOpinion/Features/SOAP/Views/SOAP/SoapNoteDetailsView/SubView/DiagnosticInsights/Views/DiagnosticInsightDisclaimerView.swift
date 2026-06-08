//
//  DiagnosticInsightDisclaimerView.swift
//  2ndOpinion
//

import SwiftUI

struct DiagnosticInsightDisclaimerView: View {
    var body: some View {
        Text(
            "This is not a diagnosis. You may have a condition that is not mentioned here. For medical advice or care, please consult a healthcare provider."
        )
        .font(.system(size: 16, weight: .regular))
        .lineSpacing(4)
        .foregroundStyle(Constants.ForegroundForegroundSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
    }
}
