//
//  SelectableTextView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.01.2026.
//


import SwiftUI

struct SelectableTextView: UIViewRepresentable, Equatable {
    let attributedString: NSAttributedString
    let style: TypographyStyle
    let renderKey: String
    
    private static let sizeCache: NSCache<NSString, NSValue> = {
        let cache = NSCache<NSString, NSValue>()
        cache.countLimit = 1000
        return cache
    }()
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.isScrollEnabled = false
        textView.tintColor = .blue43
        textView.adjustsFontForContentSizeCategory = true
        textView.isUserInteractionEnabled = true
        textView.isOpaque = false
        textView.clearsContextBeforeDrawing = false
        textView.dataDetectorTypes = []
        textView.textDragInteraction?.isEnabled = false
        textView.layoutManager.allowsNonContiguousLayout = true
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        let coordinator = context.coordinator
        if coordinator.lastRenderKey != renderKey ||
           coordinator.lastStyle != style {
            uiView.attributedText = attributedString
            coordinator.lastStyle = style
            coordinator.lastRenderKey = renderKey
            coordinator.cachedSize = nil
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var lastStyle: TypographyStyle? = nil
        var lastRenderKey: String? = nil
        var cachedWidth: CGFloat? = nil
        var cachedSize: CGSize? = nil
    }
    
    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: UITextView,
        context: Context
    ) -> CGSize? {
        guard let width = proposal.width else { return nil }
        
        let cacheKey = sizeCacheKey(for: width)
        if let cachedValue = Self.sizeCache.object(forKey: cacheKey) {
            let cachedSize = cachedValue.cgSizeValue
            context.coordinator.cachedWidth = width
            context.coordinator.cachedSize = cachedSize
            return cachedSize
        }
        
        if let cached = context.coordinator.cachedSize,
           let cachedWidth = context.coordinator.cachedWidth,
           abs(cachedWidth - width) < 1 {
            return cached
        }
        
        let attr = uiView.attributedText ?? NSAttributedString()
        let rect = attr.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )
        
        let result = CGSize(width: ceil(rect.width), height: ceil(rect.height) + 1)
        context.coordinator.cachedWidth = width
        context.coordinator.cachedSize = result
        Self.sizeCache.setObject(NSValue(cgSize: result), forKey: cacheKey)
        return result
    }
    
    static func == (lhs: SelectableTextView, rhs: SelectableTextView) -> Bool {
        lhs.renderKey == rhs.renderKey && lhs.style == rhs.style
    }
    
    private func sizeCacheKey(for width: CGFloat) -> NSString {
        let roundedWidth = Int((width * UIScreen.main.scale).rounded())
        return "\(renderKey)|\(style.cacheKey)|\(roundedWidth)" as NSString
    }
}
