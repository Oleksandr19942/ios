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
    var role: ButtonRole? = nil
    
    var body: some View {
        Button(role: role, action: action) {
            HStack(spacing: 12) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundColor(foregroundColor)
                Text(title)
                    .customFont(style: .bodyLRegular)
                    .foregroundColor(foregroundColor)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CustomMenuButton(title: "Menu", icon: "ic_bookmark_pr", action: {}, foregroundColor: .accentColor)
}
