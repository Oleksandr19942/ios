//
//  AnimatedActionButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.01.2026.
//

import SwiftUI

struct AnimatedActionButton: View {
    let defaultImage: String
    let temporaryImage: String
    let action: () -> Void

    @State private var isAnimating = false

    var body: some View {
        Button {
            Haptic.light()
            triggerAnimation()
            action()
        } label: {
            ZStack {
                Circle()
                    .fill(Color.background)
                    .scaleEffect(isAnimating ? 1 : 0.1)
                    .opacity(isAnimating ? 1 : 0)
                    .animation(.easeOut(duration: 0.2), value: isAnimating)

                Image(isAnimating ? temporaryImage : defaultImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .transition(.scale.combined(with: .opacity))
            }
            .frame(width: 32, height: 32)
        }
        .buttonStyle(.plain)
    }

    private func triggerAnimation() {
        guard !isAnimating else { return }

        withAnimation {
            isAnimating = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                isAnimating = false
            }
        }
    }
}

#Preview {
    AnimatedActionButton(defaultImage: "heart", temporaryImage: "heart.fill", action: { })
}
