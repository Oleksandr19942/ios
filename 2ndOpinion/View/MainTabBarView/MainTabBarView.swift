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
        UIApplication.bottomSafeAreaInset + 56
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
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
