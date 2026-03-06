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
    var cancelBackground: Color = .grey242
    var confirmBackground: Color
    @FocusState private var isTextFieldFocused: Bool
    
    @State private var newName: String = ""
    
    var onConfirm: (String?) -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .customFont(style: .bodyLSemibold)
                .multilineTextAlignment(.center)
            
            if let message = message, type == .delete {
                Text(message)
                    .customFont(style: .bodyMRegular)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
            }
            
            if type == .rename {
                TextField("Enter new name".localized, text: $newName)
                    .padding(12)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.blue43, lineWidth: 1)
                    )
                    .padding(.horizontal, 16)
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
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: type == .rename ? 208 : 172)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(radius: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, type == .rename ? 20 : 40)
    }
}
