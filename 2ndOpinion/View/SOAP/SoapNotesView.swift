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
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var navigationManager: NavigationManager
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
            .onChange(of: summeryViewModel.isSearchActive) { _, isActive in
                if isActive {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        navigationManager.isSoapSearchPresented = true
                    }
                } else {
                    // Wait for keyboard dismiss animation before showing the tab bar again.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            navigationManager.isSoapSearchPresented = false
                        }
                    }
                }
            }
            .onAppear {
                navigationManager.isSoapSearchPresented = summeryViewModel.isSearchActive
            }
            .onChange(of: userViewModel.user) { newUser in
                Task {
                    guard let userId = newUser?.id else { return }
                    summeryViewModel.startListening(userId: userId)
                    await summeryViewModel.fetchSummariesForUser(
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
            if summeryViewModel.allSummaries.isEmpty {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: Self.topContentInset)

                    EmptyStatePlaceholderView(
                        imageName: "emptyStateSM",
                        title: "no_summaries".localized,
                        subtitle: "no_summaries_subtitle".localized,
                        buttonTitle: nil,
                        onAdd: nil
                    )
                    .padding(.bottom, bottomContentPadding)

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            } else {
                ScrollView {
                    Color.clear
                        .frame(height: Self.topContentInset)

                    Text("Summaries".localized)
                        .font(.system(size: 32, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading)
                        .padding(.top, 16)

                    LazyVStack(spacing: 6) {
                        ForEach(summeryViewModel.allSummaries, id: \.id) { summary in
                            NavigationLink {
                                SoapNoteDetailsView(
                                    summery: summary,
                                    summeryViewModel: summeryViewModel
                                )
                            } label: {
                                ZStack(alignment: .topTrailing) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(summary.chiefComplaint ?? "soap.note.default".localized)
                                                .customFont(style: .bodyLMedium)
                                                .lineLimit(1)
                                                .truncationMode(.tail)

                                            Text(summeryViewModel.formattedDate(summary.from))
                                                .customFont(style: .bodyMRegular)
                                                .foregroundColor(Color.black.opacity(0.56))
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                    }
                                    .padding(.horizontal)
                                    .frame(height: 72)
                                    .background(Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.grey224, lineWidth: 1)
                                    )
                                    .cornerRadius(16)

                                    if summary.incomplete == false {
                                        Image(.incompleteSoap)
                                            .resizable()
                                            .frame(width: 86, height: 24)
                                            .padding(.top, 8)
                                            .padding(.trailing, 16)
                                    }

                                    if summeryViewModel.isDeletingSummary,
                                       summeryViewModel.deletingSummaryId == summary.id {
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

    private var headerView: some View {
        Group {
            if summeryViewModel.isSearchActive {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: Self.headerTopSpacing)

                    SearchBarView(
                        searchText: $summeryViewModel.searchText,
                        isSearching: $summeryViewModel.isSearching,
                        isSearchActive: $summeryViewModel.isSearchActive,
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
                .onChange(of: summeryViewModel.searchText) {
                    Task {
                        if let user = userViewModel.user {
                            await summeryViewModel.searchSummeryInChat(
                                userId: user.id,
                                query: summeryViewModel.searchText.isEmpty ? nil : summeryViewModel.searchText,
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
                        if !summeryViewModel.allSummaries.isEmpty {
                            UniversalCircleButton(action: {
                                withAnimation(.spring()) {
                                    summeryViewModel.isSearchActive = true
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
