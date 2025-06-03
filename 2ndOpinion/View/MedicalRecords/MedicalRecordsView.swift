//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI

struct MedicalRecordsView: View {
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @Binding var openMedecalRecordsView: Bool
    var openSideBar: (() -> Void)?
    
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @State private var isMenuVisible = false
    @State private var showSortFilter = false
    @State private var selectedFile: FileDataModel?
    
    init(openMedecalRecordsView: Binding<Bool>, openSideBar: (() -> Void)? = nil) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self.openSideBar = openSideBar
    }
    
    var body: some View {
        VStack() {
            MedicalRecordsHeaderView(
                openMedecalRecordsView: $openMedecalRecordsView,
                actionAddNewRecords: {},
                actionFilteRecords: { showSortFilter = true },
                openSideBar: openSideBar,
                title: "Medical Records"
            )
            
            SearchBarView(
                searchText: $searchText,
                isSearching: $isSearching,
                isSearchActive: $isSearchActive,
                showCancelButton: false,
                backgroundColor: Color.grey,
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
            
            if filesByDay.isEmpty {
                VStack {
                    Spacer()
                    Text(searchText.isEmpty ? "No health records added." : "No results found for your search.")
                        .foregroundColor(.gray)
                        .font(.title2)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    ForEach(filesByDay, id: \.date) { day in
                        Section {
                            ForEach(day.files, id: \.id) { file in
                                MedicalRecordRowView(
                                    file: file
                                )
                                .contextMenu {
                                    CustomMenuView(
                                        isMenuVisible: Binding(
                                            get: { selectedFile != nil },
                                            set: { if !$0 { selectedFile = nil } }
                                        ),
                                        file: file.id,
                                        onDelete: {
                                            Task {
                                                await fileListViewModel.deleteFile(fileId: file.id)
                                            }
                                        }
                                    )
                                }
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.grey224, lineWidth: 1)
                            )
                            .padding(.horizontal)
                        } header: {
                            DateHeaderView(dateText: DateFormatterHelper.formattedDate(day.date))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .listRowInsets(EdgeInsets())
                        }
                    }
                }
            }
        }
        .background(Color(.white))
        .onAppear {
            if let chat = chatViewModel.chat {
                let chatId = chat.id
                Task {
                    await fileListViewModel.fetchFiles(byChatId: chatId)
                }
            }
        }
        .sheet(isPresented: $showSortFilter) {
            MedicalRecordFilterView(isPresented: $showSortFilter)
                .presentationDetents([.fraction(0.65)])
                .presentationDragIndicator(.visible)
        }
    }
    
    private var filesByDay: [(date: Date, files: [FileDataModel])] {
        let calendar = Calendar.current
        
        let grouped = Dictionary(grouping: fileListViewModel.files) { file -> Date in
            guard let date = file.createdAt else { return Date.distantPast }
            return calendar.startOfDay(for: date)
        }
        
        return grouped.map { (date: $0.key, files: $0.value) }
            .sorted { $0.date > $1.date }
    }
}
