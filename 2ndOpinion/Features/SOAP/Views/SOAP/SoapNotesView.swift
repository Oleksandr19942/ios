//
//  SoapNotesListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNotesView: View {
    private static let headerTopSpacing: CGFloat = 8
    private static let topContentInset: CGFloat = 64

    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    @EnvironmentObject var navigationManager: NavigationService
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.modelContext) private var modelContext
    @FocusState private var isSearchFocused: Bool
    @Namespace private var accountOverlayNamespace

    private var bottomContentPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return UIApplication.bottomSafeAreaInset + 22
        } else {
            return UIApplication.bottomSafeAreaInset + 84
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                contentView

                headerView
                    .zIndex(1)
            }
            .navigationBarHidden(true)
            .background(Color.background)
            .onChange(of: summaryViewModel.isSearchActive) { _, isActive in
                if isActive {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        navigationManager.isSoapSearchPresented = true
                    }
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            navigationManager.isSoapSearchPresented = false
                        }
                    }
                }
            }
            .onAppear {
                navigationManager.isSoapSearchPresented = summaryViewModel.isSearchActive
            }
            .onChange(of: userViewModel.user) { newUser in
                Task {
                    guard let userId = newUser?.id else { return }
                    summaryViewModel.startListening(userId: userId)
                    await summaryViewModel.fetchSummariesForUser(
                        userId: userId,
                        modelContext: modelContext,
                        networkMonitor: networkMonitor
                    )
                }
            }
        }
        .onDisappear {
            navigationManager.isSoapSearchPresented = false
        }
    }

    private var contentView: some View {
        Group {
            if summaryViewModel.allSummaries.isEmpty {
                ScrollView {
                    Color.clear
                        .frame(height: Self.topContentInset)
                    
                    summariesHeader

                    EmptyStatePlaceholderView(
                        imageName: "emptyStateSM",
                        title: "no_summaries".localized,
                        subtitle: "no_summaries_subtitle".localized,
                        buttonTitle: nil,
                        onAdd: nil
                    )
                }
            } else {
                ScrollView {
                    Color.clear
                        .frame(height: Self.topContentInset)

                    summariesHeader

                    LazyVStack(spacing: 6) {
                        ForEach(summaryViewModel.allSummaries, id: \.id) { summary in
                            NavigationLink {
                                SoapNoteDetailsView(
                                    summary: summary,
                                    summaryViewModel: summaryViewModel
                                )
                            } label: {
                                ZStack(alignment: .topTrailing) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(summary.title ?? "soap.note.default".localized)
                                                .customFont(style: .bodyLMedium)
                                                .lineLimit(1)
                                                .truncationMode(.tail)

                                            if let displayDate = summary.date ?? summary.createdAt {
                                                Text(summaryViewModel.formattedDate(displayDate))
                                                    .customFont(style: .bodyMRegular)
                                                    .foregroundColor(Color.black.opacity(0.56))
                                                    .lineLimit(1)
                                            }
                                        }
                                        Spacer()
                                    }
                                    .padding(.horizontal)
                                    .frame(height: 72)
                                    .background(Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .inset(by: 0.5)
                                            .stroke(.black.opacity(0.08), lineWidth: 1)
                                    )
                                    .cornerRadius(16)

                                    if summary.status == .pending {
                                        CustomProgressView()
                                            .padding(.trailing, 16)
                                            .padding(.top, 8)
                                    } else if summary.status == .failed {
                                        Image(systemName: "exclamationmark.circle.fill")
                                            .foregroundColor(.red)
                                            .padding(.trailing, 16)
                                            .padding(.top, 8)
                                    }

                                    if summaryViewModel.isDeletingSummary,
                                       summaryViewModel.deletingSummaryId == summary.id {
                                        Color.white.opacity(0.7)
                                            .cornerRadius(12)
                                        CustomProgressView()
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 6)
                    .padding(.bottom, bottomContentPadding)
                }
            }
        }
    }
    
    private var summariesHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("summaries.header.title".localized)
                .font(.system(size: 32, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading)
            
            Text(summariesCountSubtitle)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Constants.LabelsVibrantSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading)
        }
        .padding(.bottom, summaryViewModel.allSummaries.isEmpty ? 64 : 16)
    }
    
    private var summariesCountSubtitle: String {
        let count = summaryViewModel.allSummaries.count
        return count == 0
            ? "summaries.count.empty".localized
            : String(format: "summaries.count".localized, count)
    }

    private var headerView: some View {
        Group {
            if summaryViewModel.isSearchActive {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: Self.headerTopSpacing)

                    SearchBarView(
                        searchText: $summaryViewModel.searchText,
                        isSearching: $summaryViewModel.isSearching,
                        isSearchActive: $summaryViewModel.isSearchActive,
                        showCancelButton: true,
                        backgroundColor: .clear,
                        placeholderText: "search.placeholder".localized,
                        cornerRadius: 25
                    )
                    .focused($isSearchFocused)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            isSearchFocused = true
                        }
                    }
                }
                .onChange(of: summaryViewModel.searchText) {
                    Task {
                        if let user = userViewModel.user {
                            await summaryViewModel.searchSummaryInChat(
                                userId: user.id,
                                query: summaryViewModel.searchText.isEmpty ? nil : summaryViewModel.searchText,
                                limit: nil
                            )
                        }
                    }
                }
            } else {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: Self.headerTopSpacing)

                    HStack(spacing: 8) {
                        if !summaryViewModel.allSummaries.isEmpty {
                            UniversalCircleButton(action: {
                                withAnimation(.spring()) {
                                    summaryViewModel.isSearchActive = true
                                }
                            }) {
                                Image(.search)
                            }
                        }

                        Spacer()
                        ZStack {
                            UserAvatarView(showsAccountMenu: true)
                            if !navigationManager.showAccountView {
                                Color.clear
                                    .frame(width: 44, height: 44)
                                    .matchedGeometryEffect(id: "accountOverlayHero", in: accountOverlayNamespace)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 40)
                    .padding(.bottom, 8)
                }
            }
        }
        .background(alignment: .top) {
            DirectionalBlurView(edge: .top)
                .frame(height: UIApplication.topSafeAreaInset + 84)
                .offset(y: -UIApplication.topSafeAreaInset)
        }
    }
}
