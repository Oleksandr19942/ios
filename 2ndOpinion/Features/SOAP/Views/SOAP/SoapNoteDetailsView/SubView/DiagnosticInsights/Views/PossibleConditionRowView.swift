//
//  PossibleConditionRowView.swift
//  2ndOpinion
//

import SwiftUI

struct PossibleConditionRowView: View {
    let condition: ConditionInsight
    let showsDivider: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 4) {
                    headerRow
                    footerRow
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if showsDivider {
                Divider()
                    .overlay(Color.black.opacity(0.08))
                    .padding(.horizontal, 16)
            }
        }
    }

    private var headerRow: some View {
        HStack(spacing: 8) {
            Text(condition.name)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.black)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(condition.probabilityPercent)%")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.black)
                .monospacedDigit()
        }
        .padding(.horizontal, 4)
    }

    private var footerRow: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(condition.careSubtitle)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.black.opacity(0.56))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.black.opacity(0.32))
                .frame(width: 24, height: 24)
        }
    }
}
