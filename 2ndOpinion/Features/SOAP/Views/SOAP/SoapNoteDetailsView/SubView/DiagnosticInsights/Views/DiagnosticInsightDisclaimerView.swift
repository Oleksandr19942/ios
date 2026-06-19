//
//  DiagnosticInsightDisclaimerView.swift
//  2ndOpinion
//

import SwiftUI

struct DiagnosticInsightDisclaimerView: View {
    var body: some View {
        Text("diagnostic_insight_disclaimer".localized)
            .font(.system(size: 16, weight: .regular))
            .lineSpacing(4)
            .foregroundStyle(Constants.ForegroundForegroundSecondary)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}
