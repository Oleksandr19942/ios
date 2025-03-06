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

    var body: some View {
        Group {
            if !isSearchActive && showScrollButton {
                Button(action: {
                    withAnimation {
                        scrollAction()
                    }
                }) {
                    Image(.scrollBotton)
                        .frame(width: 44, height: 44)
                }
                .padding(.bottom, 40)
                .padding(.trailing, 20)
                .opacity(showScrollButton ? 1 : 0)
            }
        }
    }
}
