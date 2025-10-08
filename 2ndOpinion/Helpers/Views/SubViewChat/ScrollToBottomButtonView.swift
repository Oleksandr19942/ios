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

    var body: some View {
        Group {
            if !isSearchActive && showScrollButton {
                Button(action: {
                    withAnimation {
                        scrollAction()
                    }
                }) {
                    Image(.scroollBottomChat)
                        .resizable()
                        .frame(width: 36, height: 36)
                }
                .padding(.bottom, isSelectingMessages ? 60 : 20)
                .frame(maxWidth: .infinity)
                .opacity(showScrollButton ? 1 : 0)
            }
        }
    }
}
