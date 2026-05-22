//
//  ChatMainSegmentedControl.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct ChatMainSegmentedControl: View {
    @EnvironmentObject private var navigationManager: NavigationService

    let screenTab: ChatMainTab
    let onSelect: (ChatMainTab) -> Void

    @State private var selectionWorkItem: DispatchWorkItem?

    private var isActiveScreen: Bool {
        switch screenTab {
        case .chat:
            navigationManager.activeRoute == .chat
        case .notes:
            navigationManager.activeRoute == .savedMessages
        }
    }

    private var showsSegmentedControl: Bool {
        isActiveScreen || navigationManager.isChatMainScreenTransitionActive
    }

    var body: some View {
        Group {
            if showsSegmentedControl {
                SegmentedControl(
                    items: ChatMainTab.allCases.map(\.title),
                    selectedIndex: segmentIndexBinding,
                    height: 44,
                    playsSelectionPulse: false,
                    syncSelectionFromBinding: isActiveScreen
                )
            } else {
                Color.clear
            }
        }
        .frame(height: 44)
        .onDisappear {
            selectionWorkItem?.cancel()
            selectionWorkItem = nil
            navigationManager.endChatMainScreenTransition()
        }
    }

    private var segmentIndexBinding: Binding<Int> {
        Binding(
            get: { navigationManager.chatMainSegmentIndex },
            set: { newIndex in
                guard isActiveScreen else { return }
                guard ChatMainTab.allCases.indices.contains(newIndex) else { return }
                let newTab = ChatMainTab.allCases[newIndex]
                guard newTab != screenTab else { return }

                navigationManager.chatMainSegmentIndex = newIndex
                navigationManager.beginChatMainScreenTransition()
                selectionWorkItem?.cancel()

                let workItem = DispatchWorkItem {
                    onSelect(newTab)
                    DispatchQueue.main.asyncAfter(deadline: .now() + ChatMainSectionTransition.duration) {
                        navigationManager.endChatMainScreenTransition()
                    }
                }
                selectionWorkItem = workItem
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + ChatMainSectionTransition.duration,
                    execute: workItem
                )
            }
        )
    }
}
