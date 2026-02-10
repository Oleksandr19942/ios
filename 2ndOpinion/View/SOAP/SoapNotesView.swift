//
//  SoapNotesListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import FirebaseCrashlytics
import SwiftUI

private struct SummaryNavigationItem: Identifiable, Hashable {
    let id: String
    let openInEditMode: Bool
    
    init(summary: SummeryInChat, openInEditMode: Bool) {
        self.id = summary.id
        self.openInEditMode = openInEditMode
    }
}

struct SoapNotesView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.modelContext) private var modelContext
    @FocusState private var isSearchFocused: Bool
    @State private var summaryToNavigate: SummaryNavigationItem?
    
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
            
            if summeryViewModel.allSummaries.isEmpty {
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
                            Button {
                                summaryToNavigate = SummaryNavigationItem(summary: summary, openInEditMode: false)
                            } label: {
                                ZStack {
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

                                    if summeryViewModel.isDeletingSummary,
                                       summeryViewModel.deletingSummaryId == summary.id {
                                        Color.white.opacity(0.7)
                                            .cornerRadius(12)
                                        CustomProgressView()
                                    }
                                }
                                .contextMenu {
                                    CustomMenuView(
                                        onDelete: {
                                            handleDelete(summaryId: summary.id)
                                        },
                                        onEdit: {
                                            summaryToNavigate = SummaryNavigationItem(summary: summary, openInEditMode: true)
                                        },
                                        mode: .editDelete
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
        .navigationDestination(item: $summaryToNavigate) { item in
            Group {
                if let summary = summeryViewModel.allSummaries.first(where: { $0.id == item.id }) {
                    SoapNoteDetailsView(
                        summery: summary,
                        summeryViewModel: summeryViewModel,
                        openInEditMode: item.openInEditMode
                    )
                } else {
                    ContentUnavailableView(
                        "Summary not found".localized,
                        systemImage: "doc.text.magnifyingglass",
                        description: Text("The summary may have been deleted".localized)
                    )
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Back".localized) {
                                summaryToNavigate = nil
                            }
                        }
                    }
                }
            }
            .onDisappear {
                DispatchQueue.main.async {
                    summaryToNavigate = nil
                }
            }
        }
        .navigationBarHidden(true)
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
    
    private func handleDelete(summaryId: String) {
        Task {
            try await summeryViewModel.deleteSummary(
                summaryId: summaryId,
                modelContext: chatViewModel.modelContext,
                chatViewModel: chatViewModel
            )
        }
    }
}
