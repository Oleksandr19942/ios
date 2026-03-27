//
//  ActionConfirmationPopup.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.10.2025.
//


import SwiftUI

enum PopupActionType {
    case delete
    case rename
}

struct ActionConfirmationPopup: View {
    var type: PopupActionType
    var title: String
    var message: String?
    var initialText: String = ""
    
    var cancelTitle: String = "Cancel".localized
    var confirmTitle: String
    var cancelBackground: Color = Color.black.opacity(0.04)
    var confirmBackground: Color
    
    @FocusState private var isTextFieldFocused: Bool
    @State private var newName: String = ""
    
    var onConfirm: (String?) -> Void
    var onCancel: () -> Void
    
    private let verticalSpacing: CGFloat = 16
    private let horizontalPadding: CGFloat = 16
    private let messageHorizontalPadding: CGFloat = 20
    private let topPadding: CGFloat = 16
    private let bottomButtonsPadding: CGFloat = 16
    
    private var bottomPadding: CGFloat {
        type == .rename ? 20 : 40
    }

    var body: some View {
        VStack(spacing: verticalSpacing) {
            Text(title)
                .customFont(style: .bodyLSemibold)
                .multilineTextAlignment(.center)
            
            if let message, type == .delete {
                Text(message)
                    .customFont(style: .bodyMRegular)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, messageHorizontalPadding)
            }
            
            if type == .rename {
                TextField("Enter new name".localized, text: $newName)
                    .padding(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.blue43, lineWidth: 1)
                    )
                    .padding(.horizontal, horizontalPadding)
                    .focused($isTextFieldFocused)
                    .onAppear {
                        newName = initialText
                        isTextFieldFocused = true
                    }
            }

            HStack(spacing: 12) {
                Button(action: onCancel) {
                    Text(cancelTitle)
                        .customFont(style: .buttonL)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(cancelBackground)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                        )
                }

                Button {
                    onConfirm(type == .rename ? newName : nil)
                } label: {
                    Text(confirmTitle)
                        .customFont(style: .buttonL)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(confirmBackground)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                        )
                }
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.bottom, bottomButtonsPadding)
        }
        .padding(.top, topPadding)
        .glassCardStyle(cornerRadius: 32, shadow: .bottom)
        .padding(.horizontal, horizontalPadding)
        .padding(.bottom, bottomPadding)
    }
}
