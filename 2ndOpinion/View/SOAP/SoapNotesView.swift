//
//  SoapNotesListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNotesView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @FocusState private var isSearchFocused: Bool
    
    var openSideBar: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if summeryViewModel.isSearchActive {
                SearchBarView(
                    searchText: $summeryViewModel.searchText,
                    isSearching: $summeryViewModel.isSearching,
                    isSearchActive: $summeryViewModel.isSearchActive,
                    showCancelButton: true,
                    backgroundColor: Color.white,
                    placeholderText: "search.placeholder".localized,
                    cornerRadius: 16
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
                HStack {
                    Button(action: { openSideBar() }) {
                        UserAvatarView()
                    }
                    
                    Spacer()
                    
                    if !summeryViewModel.allSummaries.isEmpty {
                        Button(action: {
                            withAnimation(.spring()) {
                                summeryViewModel.isSearchActive = true
                            }
                        }) {
                            Image(.search)
                                .padding(.trailing)
                                .frame(width: 36, height: 36)
                        }
                    }
                }
                .frame(height: 40)
                .overlay(
                    Text("summaries.title".localized)
                        .customFont(style: .bodyLSemiCustom),
                    alignment: .center
                )
            }
            
            if summeryViewModel.isLoading {
                VStack {
                    Spacer()
                    CustomProgressView()
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if summeryViewModel.allSummaries.isEmpty {
                EmptyStatePlaceholderView(
                    imageName: "emptyStateSM",
                    title: "no_summaries".localized,
                    subtitle: "no_summaries_subtitle".localized,
                    buttonTitle: nil,
                    onAdd: nil
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(summeryViewModel.allSummaries, id: \.id) { summary in
                            NavigationLink {
                                SoapNoteDetailsView(summery: summary)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(summary.title ?? "soap.note.default".localized)
                                            .customFont(style: .bodyMRegular)
                                            .lineLimit(1)
                                            .foregroundColor(Color.black.opacity(0.56))
                                            .truncationMode(.tail)
                                        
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
                                .frame(height: 96)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.grey224, lineWidth: 1)
                                )
                                .contextMenu {
                                    CustomMenuView(
                                        onDelete: {
                                            handleDelete(summaryId: summary.id)
                                        },
                                        mode: .deleteOnly
                                    )
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 6)
                }
            }
            
            Spacer()
        }
        .navigationBarHidden(true)
        .onAppear {
            Task {
                guard let userId = userViewModel.user?.id else { return }
                await summeryViewModel.fetchSummariesForUser(userId: userId)
            }
        }
        .onChange(of: userViewModel.user) { newUser in
            Task {
                guard let userId = newUser?.id else { return }
                await summeryViewModel.fetchSummariesForUser(userId: userId)
            }
        }
    }
    
    private func handleDelete(summaryId: String) {
        Task {
            do {
                let context = chatViewModel.modelContext
                try await summeryViewModel.deleteSummary(summaryId: summaryId, modelContext: context)
                
                await MainActor.run {
                    chatViewModel.messagesData.removeAll { $0.summary?.id == summaryId }
                }
            } catch {
                print("❌ Failed to delete summary:", error)
            }
        }
    }
}
