//
//  ScrollOffsetView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 09.12.2024.
//

import SwiftUI

struct ScrollOffsetView: UIViewRepresentable {
    @Binding var offset: CGFloat

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        DispatchQueue.main.async {
            if let scrollView = findScrollView(from: view) {
                scrollView.delegate = context.coordinator
            }
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(offset: $offset)
    }

    class Coordinator: NSObject, UIScrollViewDelegate {
        @Binding var offset: CGFloat

        init(offset: Binding<CGFloat>) {
            _offset = offset
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            DispatchQueue.main.async {
                self.offset = scrollView.contentOffset.y
            }
        }
    }

    private func findScrollView(from view: UIView) -> UIScrollView? {
        var superview = view.superview
        while superview != nil {
            if let scrollView = superview as? UIScrollView {
                return scrollView
            }
            superview = superview?.superview
        }
        return nil
    }
}

