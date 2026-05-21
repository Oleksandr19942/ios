//
//  ExpandableGlassMenuButton.swift
//  2ndOpinion
//

import SwiftUI

/// Reusable expandable glass menu trigger. Supports leading or trailing expansion via `menuAlignment`.
struct ExpandableGlassMenuButton<MenuContent: View, Label: View>: View {
    var menuAlignment: Alignment
    var cornerRadius: CGFloat = 32
    var defaultLabelSize: CGSize = CGSize(width: 44, height: 44)

    @ViewBuilder var label: (_ setMenuOpen: @escaping (Bool) -> Void, _ isMenuOpen: Bool) -> Label
    @ViewBuilder var menuContent: (@escaping (@escaping () -> Void) -> Void) -> MenuContent

    @State private var menuProgress: CGFloat = 0
    @State private var isMenuOpen = false
    @State private var measuredLabelSize: CGSize

    init(
        menuAlignment: Alignment = .topLeading,
        cornerRadius: CGFloat = 32,
        defaultLabelSize: CGSize = CGSize(width: 44, height: 44),
        @ViewBuilder label: @escaping (_ setMenuOpen: @escaping (Bool) -> Void, _ isMenuOpen: Bool) -> Label,
        @ViewBuilder menuContent: @escaping (@escaping (@escaping () -> Void) -> Void) -> MenuContent
    ) {
        self.menuAlignment = menuAlignment
        self.cornerRadius = cornerRadius
        self.defaultLabelSize = defaultLabelSize
        self.label = label
        self.menuContent = menuContent
        _measuredLabelSize = State(initialValue: defaultLabelSize)
    }

    private var stackAlignment: Alignment {
        switch menuAlignment {
        case .topLeading: .topLeading
        case .topTrailing: .topTrailing
        default: menuAlignment
        }
    }

    var body: some View {
        ZStack(alignment: stackAlignment) {
            if isMenuOpen {
                Color.black.opacity(0.001)
                    .contentShape(Rectangle())
                    .frame(width: 4000, height: 4000)
                    .onTapGesture { setMenuOpen(false) }
            }

            ExpandableGlassMenu(
                alignment: menuAlignment,
                progress: menuProgress,
                labelSize: measuredLabelSize,
                cornerRadius: cornerRadius
            ) {
                menuContent(closeAndPerform)
            } label: {
                label(setMenuOpen, isMenuOpen)
                    .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                        let resolved = size == .zero ? defaultLabelSize : size
                        if resolved != measuredLabelSize {
                            measuredLabelSize = resolved
                        }
                    }
            }
        }
        .frame(
            width: measuredLabelSize.width,
            height: measuredLabelSize.height,
            alignment: stackAlignment
        )
    }

    private func setMenuOpen(_ open: Bool) {
        withAnimation(.snappy(duration: 0.55, extraBounce: 0.05)) {
            isMenuOpen = open
            menuProgress = open ? 1 : 0
        }
    }

    private func closeAndPerform(_ action: @escaping () -> Void) {
        setMenuOpen(false)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.55))
            action()
        }
    }
}
