//
//  CheckboxToggleStyle.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 04.01.2025.
//

import SwiftUI

struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            configuration.isOn.toggle()
        }) {
            HStack {
                Image(configuration.isOn ? "checkmark_filled" : "checkmark")
                    .foregroundColor(configuration.isOn ? .blue : .gray)
                    .font(.system(size: 20))
                configuration.label
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
