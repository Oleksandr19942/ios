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
    @FocusState private var isSearchFocused: Bool
    
    var openSideBar: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button(action: { openSideBar() }) {
                    Image(.menu)
                        .resizable()
                        .frame(width: 36, height: 36)
                }
                Spacer()
            }
            .padding(.top, 8)
            .padding(.leading, 8)
            .overlay(
                Text("summaries.title".localized)
                    .customFont(style: TypographyStyle.buttonL),
                alignment: .center
            )
            
            if !summeryViewModel.allSummaries.isEmpty {
                SearchBarView(
                    searchText: $summeryViewModel.searchText,
                    isSearching: $summeryViewModel.isSearching,
                    isSearchActive: $summeryViewModel.isSearchActive,
                    showCancelButton: false,
                    backgroundColor: Color.grey,
                    placeholderText: "search.placeholder".localized,
                    cornerRadius: 16
                )
                .focused($isSearchFocused)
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
            }
            
            if summeryViewModel.isLoading {
                Spacer()
                CustomProgressView()
                Spacer()
            } else if summeryViewModel.allSummaries.isEmpty {
                EmptyStateSummaryView()
            } else {
                List(summeryViewModel.allSummaries, id: \.id) { summary in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(summary.title ?? "soap.note.default".localized)
                                .customFont(style: TypographyStyle.bodyMMedium)
                                .foregroundColor(.black)
                                .lineLimit(1)
                                .truncationMode(.tail)
                            Text(summeryViewModel.formattedDate(summary.from))
                                .customFont(style: TypographyStyle.bodyLRegular)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        NavigationLink("", destination: SoapNoteDetailsView(summery: summary))
                            .opacity(0)
                    }
                    .contentShape(Rectangle())
                }
                .listStyle(PlainListStyle())
            }
            
            Spacer()
        }
        .navigationBarHidden(true)
    }
}
