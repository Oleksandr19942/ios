//
//  VitalEditRowView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2026.
//

import SwiftUI

enum VitalField: String, CaseIterable {
    case heartRate
    case respiratoryRate
    case bodyTemperature
    case oxygenSaturation
    case weight

    var unitSuffix: String {
        switch self {
        case .heartRate: return " bpm".localized
        case .respiratoryRate: return " brpm".localized
        case .bodyTemperature: return " °С"
        case .oxygenSaturation: return " %"
        case .weight: return " kg".localized
        }
    }
}

struct VitalEditRowView: View {
    let title: String
    let value: String?
    @Binding var text: String
    let placeholder: String
    var editingVital: FocusState<VitalField?>.Binding
    let thisField: VitalField
    let onBeginEditing: () -> Void

    private var displayValue: String {
        var trimmed = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "-" }
        let suffix = thisField.unitSuffix
        let suffixTrimmed = suffix.trimmingCharacters(in: .whitespaces)
        if !suffixTrimmed.isEmpty, trimmed.lowercased().hasSuffix(suffixTrimmed.lowercased()) {
            trimmed = String(trimmed.dropLast(suffixTrimmed.count)).trimmingCharacters(in: .whitespaces)
        }
        return trimmed + suffix
    }

    private var isEditing: Bool {
        editingVital.wrappedValue == thisField
    }

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.primary)
                .customFont(style: .bodyLRegular16_20)
                .lineLimit(1)
                .layoutPriority(1)
            Spacer()
            ZStack(alignment: .trailing) {
                TextField(placeholder, text: $text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .customFont(style: .bodyLRegular16_20)
                    .foregroundColor(.primary)
                    .frame(maxWidth: 120)
                    .focused(editingVital, equals: thisField)
                    .opacity(isEditing ? 1 : 0)
                    .allowsHitTesting(isEditing)
                if !isEditing {
                    Text(displayValue)
                        .foregroundColor(Color.black.opacity(0.56))
                        .customFont(style: .bodyLRegular16_20)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .contentShape(Rectangle())
        .onTapGesture {
            onBeginEditing()
        }
    }
}
