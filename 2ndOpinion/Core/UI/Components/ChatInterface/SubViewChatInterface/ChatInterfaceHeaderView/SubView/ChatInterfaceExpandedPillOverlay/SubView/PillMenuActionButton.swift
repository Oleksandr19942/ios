//
//  PillMenuActionButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct PillMenuActionButton: View {
    let title: String
    let imageResource: ImageResource
    let action: () -> Void
    var isOverlayVisible: Bool = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(imageResource)
                    .renderingMode(.template)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(isOverlayVisible ? Color.gray.opacity(0.65) : .black)

                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .kerning(-0.41)
                    .foregroundStyle(isOverlayVisible ? Color.gray.opacity(0.65) : .black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(Color.black.opacity(0.04))
            .overlay {
                if isOverlayVisible {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .opacity(0.35)
                        .overlay {
                            Color.gray.opacity(0.06)
                        }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
