//
//  PossibleConditionsCardView.swift
//  2ndOpinion
//

import SwiftUI

struct PossibleConditionsCardView: View {
    let conditions: [ConditionInsight]
    let onSelect: (ConditionInsight) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            cardHeader

            VStack(spacing: 0) {
                ForEach(Array(conditions.enumerated()), id: \.element.id) { index, condition in
                    PossibleConditionRowView(
                        condition: condition,
                        showsDivider: index < conditions.count - 1,
                        onTap: { onSelect(condition) }
                    )
                }
            }
        }
        .cardStyle()
    }

    private var cardHeader: some View {
        HStack(spacing: 6) {
            Image(.possibleConditions)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
            Text("POSSIBLE CONDITIONS".localized)
                .font(.system(size: 12, weight: .semibold))
                .tracking(0.4)
                .foregroundStyle(Color.black.opacity(0.32))
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }
}
