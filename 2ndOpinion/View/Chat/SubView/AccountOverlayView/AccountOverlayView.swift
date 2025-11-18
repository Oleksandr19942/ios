//
//  AccountOverlayView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct AccountOverlayView: View {
    @Binding var isShown: Bool

    var body: some View {
        if isShown {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .transition(.opacity)
                .onTapGesture { withAnimation(.spring()) { isShown = false } }

            VStack {
                AccountView(isPresented: $isShown)
                    .opacity(isShown ? 1 : 0)
                    .animation(.easeInOut(duration: 0.45), value: isShown)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
