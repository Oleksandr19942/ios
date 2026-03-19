//
//  UniversalRowView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct UniversalRowView: View {
    let title: String
    var subtitle: String? = nil
    var textColor: Color = .primary
    var subtitleColor: Color = Color.black.opacity(0.56)
    var showImage: Bool = false
    var leadingImage: ImageResource? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            if let leadingImage {
                Image(leadingImage)
                    .frame(width: 20, height: 20)
                    .padding(.trailing, 8)
            }
            Text(title)
                .foregroundColor(textColor)
                .customFont(style: .bodyLRegular16_20)
                .lineLimit(1)
                .layoutPriority(1)
            
            Spacer()
            
            if let subtitle {
                Text(subtitle)
                    .foregroundColor(subtitleColor)
                    .customFont(style: .bodyLRegular16_20)
                    .lineLimit(1)
            }
            
            if showImage {
                Image(.arrowRightGray)
                    .frame(width: 20, height: 20)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .contentShape(Rectangle())
        .onTapGesture {
            action?()
        }
    }
}
