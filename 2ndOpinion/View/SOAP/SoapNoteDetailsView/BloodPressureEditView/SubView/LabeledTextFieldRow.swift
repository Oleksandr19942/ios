//
//  LabeledTextFieldRow.swift
//  2ndOpinion
//
//
//

import SwiftUI
import UIKit

struct LabeledTextFieldRow: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .decimalPad
    var isFocused: FocusState<Bool>.Binding? = nil

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.primary)
                .customFont(style: .bodyLRegular16_20)
                .lineLimit(1)
                .layoutPriority(1)

            Spacer()

            textField
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
    }

    @ViewBuilder
    private var textField: some View {
        if let isFocused {
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .multilineTextAlignment(.trailing)
                .customFont(style: .bodyLRegular16_20)
                .foregroundColor(.primary)
                .frame(maxWidth: 120)
                .focused(isFocused)
        } else {
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .multilineTextAlignment(.trailing)
                .customFont(style: .bodyLRegular16_20)
                .foregroundColor(.primary)
                .frame(maxWidth: 120)
        }
    }
}
