//
//  UnsavedChangesModalView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.07.2025.
//

import SwiftUI

struct UnsavedChangesModalView: View {
    var onLeave: () -> Void
    var onStay: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Unsaved changes".localized)
                    .customFont(style: TypographyStyle.h5Semi)
                    .foregroundColor(.black)

                Text("Are you sure you want to leave? Changes you made will not be saved.".localized)
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(spacing: 8) {
                    ConfirmationButtonView(
                        title: "Leave".localized,
                        action: onLeave,
                        style: .filledRed
                    )

                    ConfirmationButtonView(
                        title: "Stay".localized,
                        action: onStay,
                        style: .borderedWhite
                    )
                }
            }
            .frame(height: 212)
            .padding(.horizontal)
            .background(Color.white)
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
}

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

#Preview {
    UnsavedChangesModalView(onLeave: {}, onStay: {})
}
