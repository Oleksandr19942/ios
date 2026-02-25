//
//  EditableRowNameView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.11.2025.
//


import Foundation
import SwiftUI

struct EditableRowNameView: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var maxLength: Int? = nil
    
    var body: some View {
        HStack {
            Text(title.localized)
                .foregroundColor(.primary)
                .customFont(style: .bodyLRegular16_20)
            TextField(placeholder.localized, text: $text)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.trailing)
                .foregroundColor(.primary)
                .customFont(style: .bodyLRegular16_20)
                .onChange(of: text) {
                    text = text.removingEmojis()
                    if let maxLength = maxLength {
                        text = text.limit(maxLength)
                    }
                }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
    }
}
