//
//  DeleteConfirmationPopup.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.10.2025.
//


import SwiftUI

struct DeleteConfirmationPopup: View {
    var title: String = "Delete conversation?".localized
    var message: String = "This action can’t be undone. Are you sure you want to delete this conversation?".localized
    
    var cancelTitle: String = "Cancel".localized
    var deleteTitle: String = "Delete".localized
    
    var cancelBackground: Color = .grey242
    var deleteBackground: Color = .backgroundRed
    
    var onDelete: () -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .customFont(style: .bodyLSemibold)
                .multilineTextAlignment(.center)

            Text(message)
                .customFont(style: .bodyMRegular)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)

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

                Button(action: onDelete) {
                    Text(deleteTitle)
                        .customFont(style: .buttonL)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(deleteBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 172)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(radius: 8)
        .padding(.horizontal, 16)
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.5)
            .ignoresSafeArea()

        DeleteConfirmationPopup(
            title: "Delete conversation?",
            message: "This action can’t be undone. Are you sure you want to delete this conversation?",
            onDelete: {},
            onCancel: {}
        )
    }
}
