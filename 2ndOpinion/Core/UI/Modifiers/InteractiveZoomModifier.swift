//
//  InteractiveZoomModifier.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2026.
//

import SwiftUI

struct InteractiveZoomModifier: ViewModifier {

    private let maxScale: CGFloat

    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero

    init(maxScale: CGFloat = 5.0) {
        self.maxScale = maxScale
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .offset(offset)
            .gesture(combinedGesture)
    }

    private var combinedGesture: some Gesture {
        TapGesture(count: 2)
            .onEnded { handleDoubleTap() }
            .simultaneously(with:
                MagnifyGesture()
                    .onChanged { value in
                        scale = value.magnification.clamped(to: 1.0...maxScale)
                    }
                    .onEnded { value in
                        withAnimation(.spring()) {
                            scale = value.magnification.clamped(to: 1.0...maxScale)
                            if scale <= 1.0 { offset = .zero }
                        }
                    }
            )
            .simultaneously(with:
                DragGesture()
                    .onChanged { value in
                        guard scale > 1.0 else { return }
                        offset = value.translation
                    }
                    .onEnded { value in
                        guard scale > 1.0 else {
                            withAnimation(.spring()) { offset = .zero }
                            return
                        }
                        offset = value.translation
                    }
            )
    }

    private func handleDoubleTap() {
        withAnimation(.spring()) {
            if scale == 1.0 {
                scale = 2.0
            } else {
                scale = 1.0
                offset = .zero
            }
        }
    }
}

extension View {
    func interactiveZoom(maxScale: CGFloat = 5.0) -> some View {
        modifier(InteractiveZoomModifier(maxScale: maxScale))
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        max(range.lowerBound, min(range.upperBound, self))
    }
}
