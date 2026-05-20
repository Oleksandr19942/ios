//
//  ChatMainSegmentedControl.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct ChatMainSegmentedControl: View {
    let selectedTab: ChatMainTab
    let onSelect: (ChatMainTab) -> Void

    @State private var selectedIndex: Int

    init(
        selectedTab: ChatMainTab,
        onSelect: @escaping (ChatMainTab) -> Void
    ) {
        self.selectedTab = selectedTab
        self.onSelect = onSelect
        _selectedIndex = State(initialValue: Self.index(for: selectedTab))
    }

    var body: some View {
        SegmentedControl(
            items: ChatMainTab.allCases.map(\.title),
            selectedIndex: $selectedIndex,
            height: 44
        )
        .onAppear {
            syncSelectedIndex(with: selectedTab)
        }
        .onChange(of: selectedTab) { _, newValue in
            syncSelectedIndex(with: newValue)
        }
        .onChange(of: selectedIndex) { _, newIndex in
            guard ChatMainTab.allCases.indices.contains(newIndex) else { return }
            let newTab = ChatMainTab.allCases[newIndex]
            guard newTab != selectedTab else { return }
            onSelect(newTab)
        }
    }

    private func syncSelectedIndex(with tab: ChatMainTab) {
        let newIndex = Self.index(for: tab)
        guard selectedIndex != newIndex else { return }

        var transaction = Transaction()
        transaction.animation = nil
        withTransaction(transaction) {
            selectedIndex = newIndex
        }
    }

    private static func index(for tab: ChatMainTab) -> Int {
        ChatMainTab.allCases.firstIndex(of: tab) ?? 0
    }
}
