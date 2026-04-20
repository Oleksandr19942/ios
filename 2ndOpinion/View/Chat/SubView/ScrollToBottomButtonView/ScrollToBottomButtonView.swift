//
//  ScrollToBottomButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.02.2025.
//

import SwiftUI

struct ScrollToBottomButtonView: View {
    let scrollAction: () -> Void
    let showScrollButton: Bool
    let isSearchActive: Bool
    let isSelectingMessages: Bool
    let bottomPadding: CGFloat

    var body: some View {
        Group {
            if !isSearchActive && showScrollButton {
                UniversalCircleButton(action: {
                    withAnimation {
                        scrollAction()
                    }
                }) {
                    Image(.arrowLeft)
                        .font(.system(size: 16, weight: .semibold))
                        .rotationEffect(.degrees(-90))

                }
                .padding(.bottom, bottomPadding)
                .frame(maxWidth: .infinity)
                .opacity(showScrollButton ? 1 : 0)
            }
        }
    }
}
