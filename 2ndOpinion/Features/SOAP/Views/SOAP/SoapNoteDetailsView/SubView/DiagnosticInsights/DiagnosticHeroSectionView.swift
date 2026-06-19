//
//  DiagnosticHeroSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2026.
//

import SwiftUI

struct DiagnosticHeroSectionView: View {
    let insight: DiagnosticInsight
    let revealToken: String

    @State private var isRevealed = false
    @State private var presentedDetail: ConditionDetail?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            heroBlock

            bodyBlock
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .sheet(item: $presentedDetail) { detail in
            ConditionDetailSheetView(detail: detail)
                .presentationDetents([.large])
                .presentationCornerRadius(40)
        }
        .task(id: revealToken) {
            isRevealed = false
            guard !reduceMotion else {
                isRevealed = true
                return
            }
            try? await Task.sleep(for: DiagnosticHeroAnimation.chartRevealDelay)
            guard !Task.isCancelled else { return }
            isRevealed = true
        }
    }

    // MARK: - Hero (gauge)

    private var heroBlock: some View {
        ConditionProbabilityChartView(
            conditionName: insight.primaryCondition.name,
            probability: insight.primaryCondition.probability,
            isRevealed: isRevealed
        )
        .frame(maxWidth: .infinity)
    }

    // MARK: - Body (cards + disclaimer)

    private var bodyBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let confidence = insight.confidence {
                ConfidenceCardView(confidence: confidence)
            }

            PossibleConditionsCardView(conditions: insight.possibleConditions) { condition in
                presentedDetail = insight.detail(for: condition.id)
            }

            DiagnosticInsightDisclaimerView()
        }
        .padding(.top, 48)
    }
}

struct HeroBottomPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = .infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = min(value, nextValue())
    }
}

#if DEBUG
#Preview {
    ScrollView {
        if let insight = SummeryInChat.previewDiagnosticSample.diagnosticInsight {
            DiagnosticHeroSectionView(
                insight: insight,
                revealToken: SummeryInChat.previewDiagnosticSample.id
            )
        }
    }
    .background(Color(.systemGroupedBackground))
}
#endif
