//
//  MedicalVisitsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

struct MedicalVisitsView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @State private var showFilter = false
    
    private let tabs = ["All", "Media", "Files", "Audio"]
    @State private var selectedIndex = 0
    @GestureState private var dragOffset: CGFloat = 0
    
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack {
                MedicalRecordsHeaderView(
                    openMedecalRecordsView: .constant(false),
                    dismissAction: {
                    },
                    actionAddNewRecords: {},
                    actionFilteRecords: {
                        withAnimation {
                            showFilter.toggle()
                        }
                    },
                    openSideBar: nil,
                    title: "Medical Visits"
                )
                SearchBarView(
                    searchText: $searchText,
                    isSearching: $isSearching,
                    isSearchActive: $isSearchActive,
                    showCancelButton: false,
                    backgroundColor: Color.grey242,
                    placeholderText: "Search",
                    cornerRadius: 16
                )
                .padding(.top)
                .onChange(of: searchText) { newValue in
                    Task {
                        await fileListViewModel.fetchFiles(
                            byChatId: chatViewModel.chat?.id ?? "",
                            query: newValue.isEmpty ? nil : newValue,
                            limit: nil
                        )
                    }
                }
                TabSelectorView(tabs: tabs, selectedIndex: $selectedIndex)
                TabView(selection: $selectedIndex) {
                    ForEach(0..<tabs.count, id: \.self) { index in
                        tabView(for: index)
                            .tag(index)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                Spacer()
            }
            if showFilter {
                MedicalRecordFilterView()
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.trailing, 16)
                    .padding(.top, 38)
                    .zIndex(1)
            }
        }
        .onTapGesture {
            if showFilter {
                withAnimation {
                    showFilter = false
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    @ViewBuilder
    private func tabView(for index: Int) -> some View {
        switch tabs[index] {
        case "All":
            AllView()
        case "Media":
            MediaView()
        case "Files":
            FilesView()
        case "Audio":
            AudioView()
        default:
            EmptyView()
        }
    }
}

struct AllView: View { var body: some View { Color.white.overlay(Text("All")) } }
struct MediaView: View { var body: some View { Color.white.overlay(Text("Media")) } }
struct FilesView: View { var body: some View { Color.white.overlay(Text("Files")) } }
struct AudioView: View { var body: some View { Color.white.overlay(Text("Audio")) } }


#Preview {
    MedicalVisitsView()
}

