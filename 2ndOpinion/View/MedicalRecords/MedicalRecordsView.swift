//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI

struct MedicalRecordsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    @Binding var openMedecalRecordsView: Bool
    var openSideBar: (() -> Void)?
    
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @State private var isMenuVisible = false
    @State private var showSortFilter = false
    @State private var showSearchBar = false
    @State private var scrollOffset: CGFloat = 0
    @State private var isShowingNewRecordView = false
    @State private var sortBy: SortOption? = nil
    @State private var selectedRecord: MedicalRecord? = nil
    @State private var isEditingRecord = false
    @State private var showToast = false
    @State private var selectedFile: String?
    @State private var selectedMedicalRecordId: String?
    
    init(openMedecalRecordsView: Binding<Bool>, openSideBar: (() -> Void)? = nil) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self.openSideBar = openSideBar
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    MedicalRecordsHeaderView(
                        openMedecalRecordsView: $openMedecalRecordsView,
                        actionAddNewRecords: { isShowingNewRecordView = true },
                        actionFilteRecords: { showSortFilter = true },
                        openSideBar: openSideBar,
                        title: "Medical Records",
                        isFilterEnabled: !medicalRecordsViewModel.searchResults.isEmpty,
                        activeFiltersCount: medicalRecordsViewModel.activeFilters.count
                    )
                    
                    if showSearchBar || isSearchActive {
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
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(1)
                        .onChange(of: searchText) { newValue in
                            Task {
                                if let user = userViewModel.user {
                                    await medicalRecordsViewModel.searchMedicalRecords(
                                        userId: user.id,
                                        query: newValue.isEmpty ? nil : newValue,
                                        limit: nil
                                    )
                                }
                            }
                        }
                    }
                    
                    if filesByYear.isEmpty {
                        VStack {
                            Spacer()
                            Text(searchText.isEmpty ? "No health records added." : "No results found for your search.")
                                .customFont(style: TypographyStyle.h3Semi)
                                .foregroundColor(.gray)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollViewReader { proxy in
                            ScrollView {
                                ScrollOffsetTracker(
                                    scrollOffset: $scrollOffset,
                                    showSearchBar: $showSearchBar,
                                    isSearchActive: $isSearchActive
                                )
                                
                                ForEach(filesByYear, id: \.year) { yearGroup in
                                    Section {
                                        ForEach(yearGroup.files, id: \.id) { file in
                                            HStack {
                                                if let sortBy = sortBy {
                                                    SortLabelView(file: file, sortBy: sortBy)
                                                }
                                                MedicalRecordRowView(file: file)
                                                    .contextMenu {
                                                        CustomMenuView(
                                                            isMenuVisible: Binding(
                                                                get: { selectedFile != nil },
                                                                set: { if !$0 { selectedFile = nil } }
                                                            ),
                                                            file: file.id,
                                                            onExploreAI: {
                                                                Task {
                                                                    await handleExploreAI(fileId: file.id)
                                                                }
                                                            },
                                                            onDelete: {
                                                                Task {
                                                                    await medicalRecordsViewModel.removeAllAttachments(from: file.id)
                                                                    await medicalRecordsViewModel.removeMedicalRecord(by: file.id)
                                                                }
                                                            },
                                                            onEdit: {
                                                                createMedicalRecordViewModel.load(from: file)
                                                                selectedRecord = file
                                                                isEditingRecord = true
                                                            }
                                                        )
                                                    }
                                                    .padding(.horizontal)
                                            }
                                        }
                                    } header: {
                                        DateHeaderView(dateText: "\(yearGroup.year)")
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                            }
                            .coordinateSpace(name: "scroll")
                        }
                    }
                    NavigationLink(
                        destination: NewMedicalRecordView(),
                        isActive: $isShowingNewRecordView,
                        label: { EmptyView() }
                    )
                    .hidden()
                    
                    NavigationLink(
                        destination: NewMedicalRecordView(),
                        isActive: $isEditingRecord,
                        label: { EmptyView() }
                    )
                    .hidden()
                }
                .background(Color.white)
                .animation(.easeInOut(duration: 0.3), value: showSearchBar)
                .onAppear {
                    Task {
                        if let user = userViewModel.user {
                            await medicalRecordsViewModel.searchMedicalRecords(userId: user.id)
                        }
                    }
                }
                .onChange(of: createMedicalRecordViewModel.didCreateRecord) { newValue in
                    if newValue {
                        Task {
                            if let user = userViewModel.user {
                                await medicalRecordsViewModel.searchMedicalRecords(userId: user.id)
                                showToast = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                    withAnimation {
                                        showToast = false
                                    }
                                }
                                createMedicalRecordViewModel.didCreateRecord = false
                            }
                        }
                    }
                }
                .sheet(isPresented: $showSortFilter) {
                    MedicalRecordFilterView(isPresented: $showSortFilter, sortBy: $sortBy)
                        .presentationDetents([.fraction(0.65)])
                        .presentationDragIndicator(.visible)
                }
                if medicalRecordsViewModel.isLoading {
                    CustomProgressView()
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea()
                }
                if showToast {
                    ToastView(toast: Toast(message: "New record added successfully.", type: .addNewRecords), isShowing: $showToast)
                }
            }
        }
        .onDisappear {
            medicalRecordsViewModel.activeFilters = .init()
        }
    }
    
    var filesByYear: [(year: Int, files: [MedicalRecord])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: medicalRecordsViewModel.allRecords) { record -> Int in
            guard let date = record.createdAt?.foundationDate else { return 0 }
            return calendar.component(.year, from: date)
        }
        return grouped.map { (year: $0.key, files: $0.value) }
            .sorted { $0.year > $1.year }
    }
    
    @MainActor
    func handleExploreAI(fileId: String) async {
        selectedMedicalRecordId = fileId
        openMedecalRecordsView = false

        guard let user = userViewModel.user,
              let chatId = chatViewModel.chat?.id else {
            return
        }

        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: user.id,
            content: "Tell me more about my medical record",
            medicalRecords: [fileId],
            isUser: true
        )

        chatViewModel.messages.append(newMessage)

        await chatViewModel.sendMessage(
            chatId: chatId,
            message: "Tell me more about my medical record",
            userId: user.id,
            files: nil,
            medicalRecords: [fileId]
        )
    }

}
