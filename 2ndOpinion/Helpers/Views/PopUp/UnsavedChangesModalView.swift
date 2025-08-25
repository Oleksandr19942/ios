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

#Preview {
    UnsavedChangesModalView(onLeave: {}, onStay: {})
}
