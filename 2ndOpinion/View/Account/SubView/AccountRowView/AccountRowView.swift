//
//  AccountRowView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct AccountRowView: View {
    var icon: ImageResource
    var iconSize: CGSize = CGSize(width: 20, height: 20)
    var title: String
    var subtitle: String? = nil
    var onTap: (() -> Void)?

    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 8) {
                Image(icon)
                    .resizable()
                    .frame(width: iconSize.width, height: iconSize.height)
                
                Text(title)
                    .customFont(style: .bodyLMediumTight)
                    .foregroundColor(Color.black)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .customFont(style: .bodyLMediumTight)
                        .foregroundColor(Color.black.opacity(0.56))
                }
                
                Spacer()
            }
            .padding(.leading, 16)
        }
        .frame(height: 40)
        .contentShape(Rectangle())
    }
}
