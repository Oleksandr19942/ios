//
//  SelectableTextView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.01.2026.
//


import SwiftUI

struct SelectableTextView: UIViewRepresentable {
    let attributedString: NSAttributedString
    let style: TypographyStyle
    let id: String?
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.isScrollEnabled = false
        textView.tintColor = .blue43
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        let coordinator = context.coordinator
        if uiView.attributedText != attributedString ||
           coordinator.lastStyle != style {
            uiView.attributedText = attributedString
            coordinator.lastStyle = style
            coordinator.cachedSize = nil
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var lastStyle: TypographyStyle? = nil
        var cachedSize: CGSize? = nil
    }
    
    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: UITextView,
        context: Context
    ) -> CGSize? {
        guard let width = proposal.width else { return nil }
        
        if let cached = context.coordinator.cachedSize,
           abs(cached.width - width) < 1 {
            return cached
        }
        
        let attr = uiView.attributedText ?? NSAttributedString()
        let rect = attr.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )
        
        let result = CGSize(width: ceil(rect.width), height: ceil(rect.height) + 1)
        context.coordinator.cachedSize = result
        return result
    }
}
