//
//  ScanLightEffect.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.07.2025.
//

import SwiftUI

struct ScanLightEffect: View {
    let height: CGFloat
    @State private var offsetY: CGFloat = -100

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    .clear,
                    Color.white.opacity(0.7),
                    Color.white.opacity(0.3),
                    .clear
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 30)
            .blur(radius: 8)
            .shadow(color: .white.opacity(0.4), radius: 12)
            .offset(y: offsetY)
            .onAppear {
                withAnimation(
                    Animation.linear(duration: 1.2)
                        .repeatForever(autoreverses: false)
                ) {
                    offsetY = height + 60
                }
            }
        }
        .frame(height: height)
        .clipped()
    }
}
