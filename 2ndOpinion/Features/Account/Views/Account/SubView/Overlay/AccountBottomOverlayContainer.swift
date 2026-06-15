//
//  AccountBottomOverlayContainer.swift
//  2ndOpinion
//

import SwiftUI

struct AccountBottomOverlayContainer: View {
    @Binding var isPresented: Bool

    var body: some View {
        BottomOverlaySheet(
            isPresented: isPresented,
            onDismiss: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isPresented = false
                }
            }
        ) {
            AccountView(isPresented: $isPresented)
        }
        .zIndex(1000)
    }
}
