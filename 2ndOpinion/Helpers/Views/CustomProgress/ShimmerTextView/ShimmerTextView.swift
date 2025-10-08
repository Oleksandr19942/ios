//
//  ShimmerTextView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.09.2025.
//

import SwiftUI

struct ShimmerTextView: View {
    @Binding var isSendingMessage: Bool
    @State private var currentTextIndex = 0
    @State private var visibleLetters = 0
    @State private var isRemoving = false
    @State private var letterScales: [CGSize] = []
    @State private var waveProgress: CGFloat = 0.0
    @State private var waveTimer: Timer?

    private let texts = ["Searching".localized, "Analyzing".localized, "Composing".localized]
    private let delays: [Double] = [2, 6.2, 6.0]

    private let sendingText = "Sending".localized

    var body: some View {
        HStack(spacing: 0) {
            LottieView(filename: "Spinner")
                .frame(width: 30, height: 30)

            let word = isSendingMessage ? sendingText : texts[currentTextIndex]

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
            startLoop()
        }
        .onChange(of: isSendingMessage) {
            startLoop()
        }
        .onDisappear {
            invalidateTimer()
        }
    }
    
    private func invalidateTimer() {
        waveTimer?.invalidate()
        waveTimer = nil
    }

    private func startLoop() {
        waveTimer?.invalidate()
        if isSendingMessage {
            runSendingLoop()
        } else {
            runWordCycle(at: currentTextIndex)
        }
    }

    private func runSendingLoop() {
        guard isSendingMessage else { return }

        visibleLetters = 0
        isRemoving = false
        letterScales = Array(repeating: CGSize(width: 1.0, height: 1.0), count: sendingText.count)
        waveProgress = 0.0

        for i in 0..<sendingText.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                withAnimation(.easeOut(duration: 0.3)) {
                    visibleLetters = i + 1
                }
            }
        }

        waveTimer?.invalidate()
        waveTimer = Timer.scheduledTimer(withTimeInterval: 0.06, repeats: true) { _ in
            withAnimation(.linear(duration: 0.06)) {
                waveProgress += 0.02
                if waveProgress > 1.0 { waveProgress = 0.0 }

                for i in 0..<letterScales.count {
                    let relativePosition = CGFloat(i) / CGFloat(max(sendingText.count - 1, 1))
                    let distance = max(0, 0.2 - abs(relativePosition - waveProgress))
                    letterScales[i] = CGSize(width: 1.0 + 0.1 * (distance / 0.2),
                                             height: 1.0 + 0.08 * (distance / 0.2))
                }
            }
        }

        let appearDuration = Double(sendingText.count) * 0.15
        let removalDuration = appearDuration + 0.3

        DispatchQueue.main.asyncAfter(deadline: .now() + removalDuration) {
            guard isSendingMessage else { return }
            isRemoving = true
            for i in (0..<sendingText.count).reversed() {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(sendingText.count - i - 1) * 0.15) {
                    withAnimation(.easeIn(duration: 0.3)) {
                        visibleLetters = i
                    }
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + Double(sendingText.count) * 0.15 + 0.35) {
                if isSendingMessage {
                    runSendingLoop()
                }
            }
        }
    }

    private func runWordCycle(at index: Int) {
        guard !isSendingMessage else { return }

        let word = texts[index]
        currentTextIndex = index
        visibleLetters = 0
        isRemoving = false
        letterScales = Array(repeating: CGSize(width: 1.0, height: 1.0), count: word.count)
        waveProgress = 0.0

        for i in 0..<word.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.08) {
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
            guard !isSendingMessage else { return }
            waveTimer?.invalidate()
            isRemoving = true

            for i in (0..<word.count).reversed() {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(word.count - i - 1) * 0.08) {
                    withAnimation {
                        visibleLetters = i
                    }
                }
            }

            let removalDuration = Double(word.count) * 0.08
            DispatchQueue.main.asyncAfter(deadline: .now() + removalDuration + 0.1) {
                guard !isSendingMessage else { return }
                let nextIndex = (index + 1) % texts.count
                runWordCycle(at: nextIndex)
            }
        }
    }
}

#Preview {
    ShimmerTextView(isSendingMessage: .constant(true))
}
