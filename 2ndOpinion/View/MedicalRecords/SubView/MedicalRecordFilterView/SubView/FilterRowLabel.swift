//
//  FilterRowLabel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import SwiftUI

struct FilterRowLabel: View {
    let text: String
    let value: String?
    
    var body: some View {
        HStack {
            Text(text)
                .customFont(style: TypographyStyle.bodyLMedium)
                .foregroundColor(.primary)
            
            Spacer()
            
            if let value = value, !value.isEmpty {
                Text(value)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(.gray)
                    .padding(.trailing, 8)
            }
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .frame(height: 44)
        .contentShape(Rectangle())
    }
}

#Preview {
    FilterRowLabel(text: "Test", value: "Test")
}
