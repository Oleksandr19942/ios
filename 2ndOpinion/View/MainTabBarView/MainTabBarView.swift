//
//  MainTabBarView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//


import SwiftUI

struct MainTabContainerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var summeryViewModel: SummeryViewModel
    @EnvironmentObject private var chatViewModel: ChatViewModel
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var navigationManager: NavigationManager
    let opensOnSearch: Bool
    @State private var selectedTab: MainTab = .profile
    @State private var modernSelection: ModernTabSelection
    @State private var accessoryMessageText = ""
    @State private var accessoryShowOptions = false
    @State private var accessoryIsFilePickerPresented = false
    @State private var accessoryShowPhotoPicker = false
    @State private var accessorySelectedFiles: [URL] = []
    @State private var accessorySelectedImages: [UIImage] = []
    @State private var shouldSkipNextSearchChatCreation = false
    @FocusState private var accessoryFocusedField: ChatFocusField?

    private let tabBarHeight: CGFloat = 64
    private let tabBarBottomPadding: CGFloat = 10

    private var blurBackdropHeight: CGFloat {
        UIApplication.bottomSafeAreaInset + 96
    }

    private var isSummaryToastVisible: Bool {
        summeryViewModel.isDeletingSummary || summeryViewModel.isUpdateSummary
    }

    private var summaryToastMessage: String {
        summeryViewModel.isDeletingSummary
            ? "deleting_summary".localized
            : "updating_summary".localized
    }

    private var summaryToastBottomPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return UIApplication.bottomSafeAreaInset + 26
        } else {
            return UIApplication.bottomSafeAreaInset + 56
        }
    }

    init(opensOnSearch: Bool = false, initialTab: MainTab? = nil) {
        self.opensOnSearch = opensOnSearch

        let resolvedInitialTab = initialTab ?? .profile
        _selectedTab = State(initialValue: resolvedInitialTab)
        _modernSelection = State(
            initialValue: opensOnSearch ? .search : ModernTabSelection(tab: resolvedInitialTab)
        )
    }

    private var modernSelectionBinding: Binding<ModernTabSelection> {
        Binding(
            get: { modernSelection },
            set: { newValue in
                var transaction = Transaction()
                transaction.animation = nil
                withTransaction(transaction) {
                    modernSelection = newValue
                }
            }
        )
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if #available(iOS 26.0, *) {
                modernTabContainer
            } else {
                legacyTabContainer
            }

            if isSummaryToastVisible {
                SummaryUpdatingToastView(
                    message: summaryToastMessage,
                    bottomPadding: summaryToastBottomPadding
                )
                .allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isSummaryToastVisible)
        .onAppear {
            navigationManager.lastActiveMainTab = selectedTab
        }
    }

    @available(iOS 26.0, *)
    private var modernTabContainer: some View {
        TabView(selection: modernSelectionBinding) {
            Tab(value: ModernTabSelection.search, role: .search) {
                ChatView(
                    trailingAccessoryIcon: selectedTab.icon,
                    trailingAccessoryAction: {
                        var transaction = Transaction()
                        transaction.animation = nil
                        withTransaction(transaction) {
                            modernSelection = ModernTabSelection(tab: selectedTab)
                        }
                    }
                )
                .toolbar(.hidden, for: .tabBar)
                .toolbarBackground(.hidden, for: .tabBar)
            } label: {
                dismissTabLabel
            }

            Tab(value: ModernTabSelection.profile) {
                UserProfile()
            } label: {
                tabLabel(for: .profile)
            }

            Tab(value: ModernTabSelection.records) {
                MedicalRecordsView(
                    openMedecalRecordsView: .constant(true),
                    onExploreAIComplete: handleExploreAICompletion
                )
            } label: {
                tabLabel(for: .records)
            }

            Tab(value: ModernTabSelection.summaries) {
                SoapNotesView()
            } label: {
                tabLabel(for: .summaries)
            }
        }
        .onChange(of: modernSelection) { _, newValue in
            navigationManager.triggerUserProfileEditReset()
            switch newValue {
            case .profile:
                selectedTab = .profile
                navigationManager.lastActiveMainTab = .profile
            case .records:
                selectedTab = .records
                navigationManager.lastActiveMainTab = .records
            case .summaries:
                selectedTab = .summaries
                navigationManager.lastActiveMainTab = .summaries
            case .search:
                if shouldSkipNextSearchChatCreation {
                    shouldSkipNextSearchChatCreation = false
                } else {
                    Task {
                        await createNewChatForSearchTab()
                    }
                }
                break
            }
        }
    }

    private var legacyTabContainer: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .profile:
                    UserProfile()
                case .records:
                    MedicalRecordsView(
                        openMedecalRecordsView: .constant(true),
                        onExploreAIComplete: handleExploreAICompletion
                    )
                case .summaries:
                    SoapNotesView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) {
                MainTabBarView(
                    selectedTab: $selectedTab,
                    onAnyTabTap: {
                        navigationManager.triggerUserProfileEditReset()
                    },
                    onTrailingButtonTap: {
                        navigationManager.triggerUserProfileEditReset()
                        Task {
                            await createNewChatAndDismiss()
                        }
                    }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, tabBarBottomPadding)
                .background(alignment: .bottom) {
                    DirectionalBlurView(edge: .bottom)
                        .frame(height: blurBackdropHeight)
                        .offset(y: UIApplication.bottomSafeAreaInset + tabBarBottomPadding)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private func handleExploreAICompletion() {
        if #available(iOS 26.0, *) {
            shouldSkipNextSearchChatCreation = true
            var transaction = Transaction()
            transaction.animation = nil
            withTransaction(transaction) {
                modernSelection = .search
            }
        } else {
            dismiss()
        }
    }

    @ViewBuilder
    private func tabLabel(for tab: MainTab) -> some View {
        Label {
            Text(tab.title)
        } icon: {
            Image(tab.icon)
                .renderingMode(.template)
        }
    }

    @ViewBuilder
    private var dismissTabLabel: some View {
        Image(.sideBarChat)
            .renderingMode(.original)
    }

    @MainActor
    private func createNewChatAndDismiss() async {
        guard let userId = userViewModel.user?.id ?? userViewModel.activeAccount?.id else { return }
        dismiss()
        await chatViewModel.createAndSetupChat(for: userId)
    }

    @available(iOS 26.0, *)
    @MainActor
    private func createNewChatForSearchTab() async {
        guard let userId = userViewModel.user?.id ?? userViewModel.activeAccount?.id else { return }
        await chatViewModel.createAndSetupChat(for: userId)
    }

}

private enum ModernTabSelection: Hashable {
    case search
    case profile
    case records
    case summaries

    init(tab: MainTab) {
        switch tab {
        case .profile:
            self = .profile
        case .records:
            self = .records
        case .summaries:
            self = .summaries
        }
    }
}

#Preview {
    @Previewable @State var selectedTab: MainTab = .profile
    MainTabBarView(selectedTab: $selectedTab, onAnyTabTap: {}, onTrailingButtonTap: {})
}


struct MainTabBarView: View {
    @Binding var selectedTab: MainTab
    var onAnyTabTap: () -> Void
    var onTrailingButtonTap: () -> Void
    
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 0) {
                ForEach(MainTab.allCases, id: \.self) { tab in
                    tabItem(tab)
                }
            }
            .glassCardStyle(cornerRadius: 32, shadow: .bottom)
            .frame(maxWidth: .infinity)
            
            UniversalCircleButton(action: onTrailingButtonTap, size: 64, cornerRadius: 32) {
                Image(.sideBarChat)
                    .font(.system(size: 16, weight: .semibold))
            }
            .clipShape(Circle())
        }
        .padding(.horizontal, 16)
    }
    
    @ViewBuilder
    private func tabItem(_ tab: MainTab) -> some View {
        let isSelected = selectedTab == tab
        
        Button {
            onAnyTabTap()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 6) {
                Image(tab.icon)
                    .renderingMode(.template)
                    .foregroundStyle(isSelected ? tab.accentColor : Color.black)
                
                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? tab.accentColor : Color.black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 32)
                        .fill(Color.black.opacity(0.06))
                        .padding(2)
                        .matchedGeometryEffect(id: "TAB_BACKGROUND", in: animation)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
