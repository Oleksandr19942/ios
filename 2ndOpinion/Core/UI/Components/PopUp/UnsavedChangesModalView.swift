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
            Color.black.opacity(0.2)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: onStay)

            VStack(spacing: 8) {
                Text("Unsaved changes".localized)
                    .customFont(style: .h5Semi)
                    .foregroundColor(.black)

                Text("Are you sure you want to leave? Changes you made will not be saved.".localized)
                    .customFont(style: .bodyMRegular)
                    .foregroundColor(Color.black.opacity(0.56))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.bottom, 8)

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
            .glassCardStyle(cornerRadius: 22, shadow: .bottom)
            .padding(.horizontal)
        }
    }
}

#Preview {
    UnsavedChangesModalView(onLeave: {}, onStay: {})
}
