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

    private static let selectionPropagationDelay: TimeInterval = 0.3

    @State private var selectedIndex: Int
    @State private var selectionWorkItem: DispatchWorkItem?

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
        .onChange(of: selectedTab) { _, newValue in
            let newIndex = Self.index(for: newValue)
            if selectedIndex != newIndex {
                selectedIndex = newIndex
            }
        }
        .onChange(of: selectedIndex) { _, newIndex in
            guard ChatMainTab.allCases.indices.contains(newIndex) else { return }
            let newTab = ChatMainTab.allCases[newIndex]
            guard newTab != selectedTab else { return }
            selectionWorkItem?.cancel()
            let workItem = DispatchWorkItem {
                onSelect(newTab)
            }
            selectionWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.selectionPropagationDelay, execute: workItem)
        }
        .onDisappear {
            selectionWorkItem?.cancel()
            selectionWorkItem = nil
        }
    }

    private static func index(for tab: ChatMainTab) -> Int {
        ChatMainTab.allCases.firstIndex(of: tab) ?? 0
    }
}
