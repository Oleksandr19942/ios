//
//  ShimmerTextView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.09.2025.
//

import SwiftUI

struct ShimmerTextView: View {
    @State private var currentTextIndex = 0
    @State private var visibleLetters = 0
    @State private var isRemoving = false
    @State private var letterScales: [CGSize] = []
    @State private var waveProgress: CGFloat = 0.0
    @State private var waveTimer: Timer?
    @State private var isAnimating = false

    private let texts = ["Searching".localized, "Analyzing".localized, "Composing".localized]
    private let delays: [Double] = [2, 6.2, 6.0]

    var body: some View {
        HStack(spacing: 0) {
            LottieView(filename: "Spinner")
                .frame(width: 30, height: 30)

            let word = texts[currentTextIndex]

            ForEach(Array(word.prefix(visibleLetters).enumerated()), id: \.offset) { index, letter in
                let relativePosition = CGFloat(index) / CGFloat(max(word.count - 1, 1))
                let distance = abs(relativePosition - waveProgress)
                let isHighlighted = distance < 0.2

                Text(String(letter))
                    .customFont(style: .bodyLMedium)
                    .foregroundColor(isHighlighted ? Color(white: 0.45) : .gray)
                    .scaleEffect(letterScales.count > index ? letterScales[index] : CGSize(width: 1.0, height: 1.0))
                    .animation(.easeInOut(duration: 0.2), value: letterScales)
                    .transition(
                        isRemoving
                        ? .move(edge: .top).combined(with: .opacity)
                        : .move(edge: .bottom).combined(with: .opacity)
                    )
            }
        }
        .id(currentTextIndex)
        .onAppear {
            isAnimating = true
            startLoop()
        }
        .onDisappear {
            isAnimating = false
            invalidateTimer()
        }
    }
    
    private func invalidateTimer() {
        waveTimer?.invalidate()
        waveTimer = nil
    }

    private func startLoop() {
        waveTimer?.invalidate()
        runWordCycle(at: currentTextIndex)
    }

    private func runWordCycle(at index: Int) {
        guard isAnimating else { return }

        let word = texts[index]
        currentTextIndex = index
        visibleLetters = 0
        isRemoving = false
        letterScales = Array(repeating: CGSize(width: 1.0, height: 1.0), count: word.count)
        waveProgress = 0.0

        for i in 0..<word.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.08) {
                guard isAnimating else { return }
                withAnimation {
                    visibleLetters = i + 1
                }
            }
        }

        waveTimer?.invalidate()
        waveTimer = Timer.scheduledTimer(withTimeInterval: 0.04, repeats: true) { _ in
            withAnimation(.linear(duration: 0.04)) {
                waveProgress += 0.03
                if waveProgress > 1.0 { waveProgress = 0.0 }

                for i in 0..<letterScales.count {
                    let relativePosition = CGFloat(i) / CGFloat(max(word.count - 1, 1))
                    let distance = max(0, 0.2 - abs(relativePosition - waveProgress))
                    letterScales[i] = CGSize(width: 1.0 + 0.1 * (distance / 0.2),
                                             height: 1.0 + 0.08 * (distance / 0.2))
                }
            }
        }

        let appearDuration = Double(word.count) * 0.08
        let totalDelay = appearDuration + delays[index]

        DispatchQueue.main.asyncAfter(deadline: .now() + totalDelay) {
            guard isAnimating else { return }
            waveTimer?.invalidate()
            isRemoving = true

            for i in (0..<word.count).reversed() {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(word.count - i - 1) * 0.08) {
                    guard isAnimating else { return }
                    withAnimation {
                        visibleLetters = i
                    }
                }
            }

            let removalDuration = Double(word.count) * 0.08
            DispatchQueue.main.asyncAfter(deadline: .now() + removalDuration + 0.1) {
                guard isAnimating else { return }
                let nextIndex = (index + 1) % texts.count
                runWordCycle(at: nextIndex)
            }
        }
    }
}

#Preview {
    ShimmerTextView()
}
