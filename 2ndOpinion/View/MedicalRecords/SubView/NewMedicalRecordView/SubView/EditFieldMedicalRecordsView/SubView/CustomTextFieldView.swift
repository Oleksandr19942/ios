//
//  CustomTextFieldView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct CustomTextFieldView: View {
    var placeholder: String
    @Binding var text: String
    @FocusState var isFocused: Bool
    
    var body: some View {
        TextField(placeholder, text: $text)
            .customFont(style: .bodyLRegular)
            .foregroundColor(.black)
            .tint(.black)
            .onChange(of: text) { newValue in
                text = newValue.limit(64)
            }
            .padding(.horizontal)
            .frame(height: 48)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.grey242, lineWidth: 1)
            )
            .padding(.horizontal)
            .focused($isFocused)
    }
}
