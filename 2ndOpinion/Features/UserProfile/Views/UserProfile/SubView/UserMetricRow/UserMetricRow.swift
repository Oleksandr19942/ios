//
//  UserMetricRow.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 26.08.2025.
//

import SwiftUI

enum UserMetricField: String, CaseIterable {
    case height
    case weight
}

struct UserMetricRow: View {
    let label: String
    @Binding var value: String
    var unit: String?
    var editingMetric: FocusState<UserMetricField?>.Binding
    let thisField: UserMetricField
    var leadingImage: ImageResource? = nil
    var showImage: Bool = false
    let onBeginEditing: () -> Void

    private func filteredValue(_ newValue: String) -> String {
        let allowed = CharacterSet(charactersIn: "0123456789.,")
        let trimmed = newValue.filter { char in
            char.unicodeScalars.first.map { allowed.contains($0) } ?? false
        }
        let separator: Character = trimmed.first(where: { $0 == "," || $0 == "." }) ?? "."
        let normalized = trimmed.replacingOccurrences(of: ",", with: ".")
        let parts = normalized.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        let integerPart = String(parts.first ?? "")
        let fractionDigits = parts.count > 1 ? String(parts[1]).filter(\.isNumber) : ""

        let maxInteger: Int
        let maxFraction: Int
        switch thisField {
        case .height:
            maxInteger = 3
            maxFraction = 1
        case .weight:
            maxInteger = 3
            maxFraction = 2
        }

        let limitedInteger = String(integerPart.prefix(maxInteger))
        let limitedFraction = String(fractionDigits.prefix(maxFraction))
        let hasSeparator = trimmed.contains(",") || trimmed.contains(".")
        if limitedFraction.isEmpty, !hasSeparator {
            return limitedInteger
        }
        return limitedInteger + String(separator) + limitedFraction
    }

    private var displayValue: String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "title_not_set".localized }
        if let unit = unit, !unit.isEmpty {
            return trimmed + " " + unit
        }
        return trimmed
    }

    private var isEditing: Bool {
        editingMetric.wrappedValue == thisField
    }

    var body: some View {
        HStack {
            if let leadingImage {
                Image(leadingImage)
                    .frame(width: 20, height: 20)
                    .padding(.trailing, 8)
            }
            Text(label)
                .customFont(style: .bodyLRegular16_20)
                .foregroundColor(.primary)
            Spacer()
            ZStack(alignment: .trailing) {
                TextField("title_not_set".localized, text: $value)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .onChange(of: value) { _, newValue in
                        let filtered = filteredValue(newValue)
                        if filtered != newValue {
                            value = filtered
                        }
                    }
                    .customFont(style: .bodyLRegular16_20)
                    .foregroundColor(.primary)
                    .frame(maxWidth: 120)
                    .focused(editingMetric, equals: thisField)
                    .opacity(isEditing ? 1 : 0)
                    .allowsHitTesting(isEditing)
                if !isEditing {
                    Text(displayValue)
                        .foregroundStyle(.secondary)
                        .customFont(style: .bodyLRegular16_20)
                        .lineLimit(1)
                }
            }

            if showImage {
                Image(.arrowRightGray)
                    .frame(width: 20, height: 20)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onBeginEditing()
        }
    }
}
