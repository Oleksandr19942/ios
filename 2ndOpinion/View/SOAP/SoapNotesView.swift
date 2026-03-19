//
//  SoapNotesListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNotesView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.modelContext) private var modelContext
    @FocusState private var isSearchFocused: Bool

    private var bottomContentPadding: CGFloat {
        UIApplication.bottomSafeAreaInset + 84
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(alignment: .leading, spacing: 16) {
                    if summeryViewModel.isSearchActive {
                        SearchBarView(
                            searchText: $summeryViewModel.searchText,
                            isSearching: $summeryViewModel.isSearching,
                            isSearchActive: $summeryViewModel.isSearchActive,
                            showCancelButton: true,
                            backgroundColor: Color.white,
                            placeholderText: "search.placeholder".localized,
                            cornerRadius: 25
                        )
                        .focused($isSearchFocused)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                isSearchFocused = true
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
                            UniversalCircleButton(action: {
                                withAnimation(.spring()) {
                                    navigationManager.showAccountView = true
                                }
                            }) {
                                UserAvatarView()
                            }
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 40)
                    }

                    if summeryViewModel.allSummaries.isEmpty {
                        EmptyStatePlaceholderView(
                            imageName: "emptyStateSM",
                            title: "no_summaries".localized,
                            subtitle: "no_summaries_subtitle".localized,
                            buttonTitle: nil,
                            onAdd: nil
                        )
                        .padding(.bottom, bottomContentPadding)
                    } else {
                        ScrollView {
                            Text("Health Records".localized)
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
                .navigationBarHidden(true)
                .background(Color.background)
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

                AccountOverlayView(isShown: $navigationManager.showAccountView)
            }
        }
    }
}
