//
//  SummaryUpdatingToastView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2026.
//


import SwiftUI

struct SummaryUpdatingToastView: View {
    let message: String
    var bottomPadding: CGFloat = 16

    var body: some View {
        HStack(spacing: 12) {
            DotsCircleActivityIndicator()

            Text(message)
                .customFont(style: .bodyLMedium)
                .foregroundColor(.white)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer()
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .background(Color.black.opacity(0.56))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.bottom, bottomPadding)
        .padding(.horizontal, 16)
    }
}

private struct DotsCircleActivityIndicator: View {
    private let dotCount = 7
    private let dotSize: CGFloat = 4
    private let radius: CGFloat = 8
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            ForEach(0..<dotCount, id: \.self) { i in
                let angleDeg = 360 * Double(i) / Double(dotCount) + rotation
                let angleRad = angleDeg * .pi / 180
                Circle()
                    .fill(.white)
                    .frame(width: dotSize, height: dotSize)
                    .opacity(0 + 1 * (0.4 + 0.7 * cos(angleRad)))
                    .offset(y: -radius)
                    .rotationEffect(.degrees(360 * Double(i) / Double(dotCount)))
            }
        }
        .frame(width: 24, height: 24)
        .rotationEffect(.degrees(rotation))
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}


#Preview {
    ZStack {
        Color.black.opacity(0.3).ignoresSafeArea()
        SummaryUpdatingToastView(message: "Summary is updating ...")
    }
}
