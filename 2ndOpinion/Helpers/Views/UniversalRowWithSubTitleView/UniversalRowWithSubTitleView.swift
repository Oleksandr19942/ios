//
//  UniversalRowWithSubTitleView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2026.
//

import SwiftUI

struct UniversalRowWithSubTitleView: View {
    let title: String
    var subtitle: String? = nil
    var subtitleImage: String? = nil
    var textColor: Color = .primary
    var subtitleColor: Color = Color.black.opacity(0.56)
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            VStack(alignment: .leading,spacing: 4) {
                Text(title)
                    .foregroundColor(textColor)
                    .customFont(style: .bodyLRegular16_20)
                    .lineLimit(1)
                    .layoutPriority(1)
                
                if let subtitle {
                    Text(subtitle)
                        .foregroundColor(Color.black.opacity(0.56))
                        .customFont(style: .bodySRegular)
                        .lineLimit(1)
                }
            }
            Spacer()
            
            if let subtitleImage {
                Text(subtitleImage)
                    .foregroundColor(subtitleColor)
                    .customFont(style: .bodyLRegular16_20)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 60)
        .contentShape(Rectangle())
        .onTapGesture {
            action?()
        }
    }
}
