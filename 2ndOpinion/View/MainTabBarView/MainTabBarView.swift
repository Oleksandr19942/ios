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
    @State private var selectedTab: MainTab = .profile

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
    }

    @available(iOS 26.0, *)
    private var modernTabContainer: some View {
        TabView(selection: modernSelectionBinding) {
            Tab(value: ModernTabSelection.profile) {
                UserProfile()
            } label: {
                tabLabel(for: .profile)
            }

            Tab(value: ModernTabSelection.records) {
                MedicalRecordsView(
                    openMedecalRecordsView: .constant(true),
                    onExploreAIComplete: {
                        dismiss()
                    }
                )
            } label: {
                tabLabel(for: .records)
            }

            Tab(value: ModernTabSelection.summaries) {
                SoapNotesView()
            } label: {
                tabLabel(for: .summaries)
            }

            Tab(value: ModernTabSelection.dismissAction, role: .search) {
                EmptyView()
            } label: {
                dismissTabLabel
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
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
                        onExploreAIComplete: {
                            dismiss()
                        }
                    )
                case .summaries:
                    SoapNotesView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) {
                MainTabBarView(
                    selectedTab: $selectedTab,
                    onTrailingButtonTap: {
                        dismiss()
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

    @available(iOS 26.0, *)
    private var modernSelectionBinding: Binding<ModernTabSelection> {
        Binding(
            get: {
                ModernTabSelection(tab: selectedTab)
            },
            set: { newValue in
                switch newValue {
                case .profile:
                    selectedTab = .profile
                case .records:
                    selectedTab = .records
                case .summaries:
                    selectedTab = .summaries
                case .dismissAction:
                    dismiss()
                }
            }
        )
    }
}

@available(iOS 26.0, *)
private enum ModernTabSelection: Hashable {
    case profile
    case records
    case summaries
    case dismissAction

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
    MainTabBarView(selectedTab: $selectedTab, onTrailingButtonTap: {})
}


struct MainTabBarView: View {
    @Binding var selectedTab: MainTab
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
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 6) {
                Image(tab.icon)
                    .renderingMode(.template)
                    .foregroundStyle(isSelected ? selectedTab.accentColor : Color.black)
                
                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Color.blue43 : Color.black)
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
