//
//  CustomMenuButton.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.02.2025.
//

import SwiftUI

struct CustomMenuButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    let foregroundColor: Color
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(foregroundColor)
                Spacer()
                Image(icon)
                    .frame(width: 16, height: 16)
                    .padding(.trailing, 8)
            }
            .padding(.vertical, 3)
            .padding(.horizontal, 8)
        }
        .buttonStyle(.plain) 
        .padding(.leading, 8)
    }
}

#Preview {
    CustomMenuButton(title: "Menu", icon: "star.fill", action: {}, foregroundColor: .accentColor)
}
