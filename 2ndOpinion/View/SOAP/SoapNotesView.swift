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
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @FocusState private var isSearchFocused: Bool

    var openSideBar: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button(action: {
                    openSideBar()
                }) {
                    Image(.menu)
                        .resizable()
                        .frame(width: 36, height: 36)
                }
                Spacer()
            }
            .padding(.top, 8)
            .padding(.leading, 8)
            .overlay(
                Text("Summaries")
                    .customFont(style: TypographyStyle.buttonL),
                alignment: .center
            )
            
//            SearchBarView(
//                searchText: $searchText,
//                isSearching: $isSearching,
//                isSearchActive: $isSearchActive,
//                showCancelButton: false,
//                backgroundColor: Color.grey,
//                placeholderText: "Search",
//                cornerRadius: 16
//            )
//            .focused($isSearchFocused)
//            .padding(.top)
//            .transition(.asymmetric(
//                insertion: .move(edge: .top).combined(with: .opacity),
//                removal: .move(edge: .top).combined(with: .opacity)
//            ))
//            .onChange(of: searchText) { newValue in
//                Task {
//                    if let user = userViewModel.user {
//                        await summeryViewModel.searchSummeryInChat(
//                            userId: user.id,
//                            query: newValue.isEmpty ? nil : newValue,
//                            limit: nil
//                        )
//                    }
//                }
//            }
            
            if summeryViewModel.isLoading {
                CustomProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                List(summeryViewModel.allSummaries, id: \.id) { summary in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("SOAP Note #\(summeryViewModel.noteNumber(for: summary))")
                                .customFont(style: TypographyStyle.bodyMMedium)
                                .foregroundColor(.black)
                            Text(summeryViewModel.formattedDate(summary.from))
                                .customFont(style: TypographyStyle.bodyLRegular)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        NavigationLink("", destination: SoapNoteDetailsView(summery: summary)
                        )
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
