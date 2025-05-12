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
    let file: FileDataModel?
    
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @State private var isMenuVisible = false
    @State private var selectedFile: FileDataModel?
    @State private var menuPosition: CGPoint = .zero
    @State private var menuPositions: [String: CGPoint] = [:]
    @State private var hasFilesInitially: Bool = false
    
    init(openMedecalRecordsView: Binding<Bool>, file: FileDataModel? = nil, openSideBar: (() -> Void)? = nil) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self.file = file
        self.openSideBar = openSideBar
    }
    
    var body: some View {
        ZStack {
            VStack {
                MedicalRecordsHeaderView(openMedecalRecordsView: $openMedecalRecordsView, action: {
                    
                }, openSideBar: openSideBar)
                
                if hasFilesInitially {
                    SearchBarView(
                        searchText: $searchText,
                        isSearching: $isSearching,
                        isSearchActive: $isSearchActive,
                        showCancelButton: false,
                        backgroundColor: Color.grey242,
                        placeholderText: "Search test results",
                        cornerRadius: 16
                    )
                    .onChange(of: searchText) { newValue in
                        Task {
                            await fileListViewModel.fetchFiles(
                                byChatId: chatViewModel.chat?.id ?? "",
                                query: newValue.isEmpty ? nil : newValue,
                                limit: nil
                            )
                        }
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
                    List {
                        ForEach(filesByDay, id: \.date) { day in
                            Section {
                                ForEach(day.files, id: \.id) { file in
                                    MedicalRecordRowView(
                                        file: file,
                                        isMenuVisible: $selectedFile,
                                        onMenuToggle: { position in
                                            withAnimation {
                                                selectedFile = file
                                                menuPositions[file.id] = position
                                            }
                                        }
                                    )
                                }
                            } header: {
                                DateHeaderView(dateText: dateHeaderText(for: day.date))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .listRowInsets(EdgeInsets())
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .background(Color(.white))
            .edgesIgnoringSafeArea(.bottom)
            if let file = selectedFile, let position = menuPositions[file.id] {
                Color.black.opacity(0.1)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        withAnimation {
                            selectedFile = nil
                        }
                    }
                    .zIndex(0)
                
                CustomMenuView(
                    isMenuVisible: Binding(
                        get: { selectedFile != nil },
                        set: { if !$0 { selectedFile = nil } }
                    ),
                    file: file.id,
                    onDelete: {
                        Task {
                            await fileListViewModel.deleteFile(fileId: file.id)
                            hasFilesInitially = !fileListViewModel.files.isEmpty
                        }
                    }
                )
                .position(x: position.x, y: position.y)
                .transition(.opacity)
                .zIndex(1)
            }
            
        }
        .onAppear {
            if let chat = chatViewModel.chat {
                let chatId = chat.id
                print("Fetching files for chatId: \(chatId)")
                Task {
                    await fileListViewModel.fetchFiles(byChatId: chatId)
                    hasFilesInitially = !fileListViewModel.files.isEmpty
                }
            } else {
                print("Chat is missing.")
            }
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
    
    private func dateHeaderText(for date: Date) -> String {
        let calendar = Calendar.current
        let today = Date()
        
        if calendar.isDate(date, inSameDayAs: today) {
            return "Today"
        }
        
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
}
