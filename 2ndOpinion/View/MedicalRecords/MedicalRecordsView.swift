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
    @EnvironmentObject var attachmentViewModel: AttachmentViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @Binding var openMedecalRecordsView: Bool
    @Binding var isSelectionMode: Bool
    var openSideBar: (() -> Void)?
    let isOpenedFromSheet: Bool
    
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
    @State private var addedRecordsCount = 0
    @State private var showSubscriptionSheet = false
    let isCompactHeight = UIScreen.main.bounds.height < 700
    
    init(
        openMedecalRecordsView: Binding<Bool>,
        isSelectionMode: Binding<Bool>? = nil,
        isOpenedFromSheet: Bool = false,
        openSideBar: (() -> Void)? = nil
    ) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self._isSelectionMode = isSelectionMode ?? .constant(false)
        self.isOpenedFromSheet = isOpenedFromSheet
        self.openSideBar = openSideBar
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    if isOpenedFromSheet {
                        MedicalRecordsHeaderView(
                            openMedecalRecordsView: $openMedecalRecordsView,
                            dismissAction: {
                                openMedecalRecordsView = false
                                medicalRecordsViewModel.selectedMedicalRecordIds.removeAll()
                            },
                            saveAction: {
                                openMedecalRecordsView = false
                            },
                            showSaveButton: true,
                            isSaveDisabled: false,
                            title: "Medical Records",
                            useCancelTextButton: true,
                            showActions: true,
                            saveButtonTitle: "Done"
                        )
                        .padding(.top, 16)
                    } else {
                        MedicalRecordsHeaderView(
                            openMedecalRecordsView: $openMedecalRecordsView,
                            actionAddNewRecords: {
                                let createdRecordsCount = medicalRecordsViewModel.allRecords.count
                                if subscriptionViewModel.isPremiumUser || createdRecordsCount == 0 {
                                    isShowingNewRecordView = true
                                } else {
                                    showSubscriptionSheet = true
                                }
                            },
                            actionFilteRecords: { showSortFilter = true },
                            openSideBar: openSideBar,
                            title: "Medical Records",
                            activeFiltersCount: medicalRecordsViewModel.activeFilters.count,
                            showMenuButton: true
                        )
                        .sheet(isPresented: $showSubscriptionSheet) {
                            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                                .presentationDragIndicator(.visible)
                                .environmentObject(subscriptionViewModel)
                        }
                    }
                    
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
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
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
                        EmptyStateMedicalRecordsView(searchText: searchText)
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
                                                if isSelectionMode {
                                                    Button(action: {
                                                        medicalRecordsViewModel.toggleSelection(for: file.id)
                                                    }) {
                                                        Image(systemName: medicalRecordsViewModel.selectedMedicalRecordIds.contains(file.id) ? "checkmark.circle.fill" : "circle")
                                                            .resizable()
                                                            .frame(width: 20, height: 20)
                                                            .foregroundColor(medicalRecordsViewModel.selectedMedicalRecordIds.contains(file.id) ? .blue43 : .gray)
                                                    }
                                                    .padding(.leading)
                                                }

                                                
                                                if let sortBy = sortBy {
                                                    SortLabelView(file: file, sortBy: sortBy)
                                                }
                                                MedicalRecordRowView(file: file, openMedecalRecordsView: $openMedecalRecordsView)
                                                    .contextMenu {
                                                        CustomMenuView(
                                                            isMenuVisible: Binding(
                                                                get: { selectedFile != nil },
                                                                set: { if !$0 { selectedFile = nil } }
                                                            ),
                                                            file: file.id,
                                                            onExploreAI: {
                                                                Task {
                                                                    await handleExploreAI(fileIds: [file.id])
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
                                                                attachmentViewModel.mapFromCustomFiles(file.attachments?.compactMap { $0 } ?? [])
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
                        destination: NewMedicalRecordView(isEditMode: true),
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
                        .presentationDetents(isCompactHeight ? [] : [.fraction(0.65)])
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
                        .padding(.top, 70)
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
    func handleExploreAI(fileIds: [String]) async {
        guard let user = userViewModel.user,
              let chatId = chatViewModel.chat?.id else {
            return
        }

        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: user.id,
            content: nil,
            medicalRecords: fileIds,
            isUser: true
        )

        chatViewModel.messages.append(newMessage)
        openMedecalRecordsView = false
        medicalRecordsViewModel.selectedMedicalRecordIds.removeAll()

        await chatViewModel.sendMessage(
            chatId: chatId,
            message: nil,
            userId: user.id,
            files: nil,
            medicalRecords: fileIds
        )
    }
}
