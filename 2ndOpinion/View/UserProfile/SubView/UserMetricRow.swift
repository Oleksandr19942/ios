//
//  UserMetricRow.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 26.08.2025.
//

import SwiftUI

struct UserMetricRow: View {
    let label: String
    @Binding var value: String
    var unit: String? = nil
    var onDone: (() -> Void)? = nil
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack {
            Text(label)
                .customFont(style: .bodyLRegular16_20)
            Spacer()
            KeyboardToolbarTextField(
                text: $value,
                placeholder: "title_not_set".localized,
                textColor: .gray,
                onDone: onDone
            )
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 120)
            .focused($isFocused)
            if let unit, !unit.isEmpty, !value.trimmingCharacters(in: .whitespaces).isEmpty, value.rangeOfCharacter(from: .decimalDigits) != nil {
                Text(unit)
                    .foregroundColor(Color.black.opacity(0.56))
                    .customFont(style: .bodyLRegular16_20)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = true
        }
    }
}

