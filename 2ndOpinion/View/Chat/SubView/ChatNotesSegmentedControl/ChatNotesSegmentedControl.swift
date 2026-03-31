//
//  ChatNotesSegmentedControl.swift
//  2ndOpinion
//
//  Created by Codex on 13.03.2026.
//

import SwiftUI

struct ChatNotesSegmentedControl: View {
    enum Tab: String, CaseIterable, Hashable {
        case chat
        case notes

        var title: String {
            switch self {
            case .chat:
                return "Chat".localized
            case .notes:
                return "Notes".localized
            }
        }
    }

    let selectedTab: Tab
    let onSelect: (Tab) -> Void

    @Namespace private var selectionNamespace
    @State private var animatedTab: Tab
    @State private var isContainerAnimating = false

    init(
        selectedTab: Tab,
        onSelect: @escaping (Tab) -> Void
    ) {
        self.selectedTab = selectedTab
        self.onSelect = onSelect
        _animatedTab = State(initialValue: selectedTab)
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button {
                    guard animatedTab != tab else {
                        onSelect(tab)
                        return
                    }
                    Haptic.light()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
                        animatedTab = tab
                    }
                    triggerContainerAnimation()

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                        onSelect(tab)
                    }
                } label: {
                    Text(tab.title)
                        .customFont(style: .bodyLMedium)
                        .foregroundColor(Color.black.opacity(animatedTab == tab ? 0.96 : 0.68))
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .contentShape(Capsule())
                        .background {
                            if animatedTab == tab {
                                selectedBubble
                                    .matchedGeometryEffect(id: "chat_notes_selection", in: selectionNamespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .frame(height: 44)
        .glassCardStyle(cornerRadius: 22,shadow: .bottom)
        .scaleEffect(isContainerAnimating ? 1.035 : 1.0)
        .saturation(isContainerAnimating ? 1.14 : 1.0)
        .brightness(isContainerAnimating ? 0.02 : 0.0)
        .onChange(of: selectedTab) { _, newValue in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
                animatedTab = newValue
            }
            triggerContainerAnimation()
        }
    }

    @ViewBuilder
    private var selectedBubble: some View {
        Capsule()
            .fill(Color.black.opacity(0.06))
    }

    private func triggerContainerAnimation() {
        withAnimation(.easeOut(duration: 0.13)) {
            isContainerAnimating = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                isContainerAnimating = false
            }
        }
    }
}
