//
//  EmptyStateChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.10.2025.
//

import SwiftUI

struct EmptyStateChatView: View {
    let isVisible: Bool

    var body: some View {
        VStack {
            Image(.emptyStateChat)
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 40)
                .opacity(isVisible ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transition(.opacity)
        .padding(.bottom, 80)
    }
}
