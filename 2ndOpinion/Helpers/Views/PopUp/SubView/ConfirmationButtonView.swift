//
//  ConfirmationButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.08.2025.
//

import SwiftUI

struct ConfirmationButtonView: View {
    var title: String
    var action: () -> Void
    var style: Style

    enum Style {
        case filledRed
        case borderedWhite
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .customFont(style: TypographyStyle.bodyLMedium)
                .frame(height: 44)
                .frame(maxWidth: .infinity)
                .background(backgroundColor)
                .foregroundColor(foregroundColor)
                .overlay(borderOverlay)
                .cornerRadius(12)
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .filledRed:
            return .red
        case .borderedWhite:
            return .white
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .filledRed:
            return .white
        case .borderedWhite:
            return .black
        }
    }

    private var borderOverlay: some View {
        Group {
            if style == .borderedWhite {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
            } else {
                EmptyView()
            }
        }
    }
}
