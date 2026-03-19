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
    @EnvironmentObject var navigationManager: NavigationManager
    @Binding var openMedecalRecordsView: Bool
    @Binding var isSelectionMode: Bool
    var onExploreAIComplete: (() -> Void)?
    let isOpenedFromSheet: Bool
    var isPresentedAsSheet: Bool = false
    
    @State private var showToast = false
    @State private var selectedFile: String?
    @FocusState private var isSearchFieldFocused: Bool
    let isCompactHeight = UIScreen.main.bounds.height < 700
    
    init(
        openMedecalRecordsView: Binding<Bool>,
        isSelectionMode: Binding<Bool>? = nil,
        isOpenedFromSheet: Bool = false,
        isPresentedAsSheet: Bool = false,
        onExploreAIComplete: (() -> Void)? = nil
    ) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self._isSelectionMode = isSelectionMode ?? .constant(false)
        self.isOpenedFromSheet = isOpenedFromSheet
        self.isPresentedAsSheet = isPresentedAsSheet
        self.onExploreAIComplete = onExploreAIComplete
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
                            title: "MedicalRecords".localized,
                            useCancelTextButton: true,
                            showActions: true,
                            saveButtonTitle: "done".localized
                        )
                        .padding(.top, 16)
                    } else {
                        MedicalRecordsHeaderView(
                            openMedecalRecordsView: $openMedecalRecordsView,
                            actionAddNewRecords: {
                                let createdRecordsCount = medicalRecordsViewModel.allRecords.count
                                if subscriptionViewModel.isPremiumUser || createdRecordsCount == 0 {
                                    createMedicalRecordViewModel.isShowingNewRecordView = true
                                } else {
                                    subscriptionViewModel.showSubscriptionSheet = true
                                }
                            },
                            actionFilteRecords: { medicalRecordsViewModel.showSortFilter = true },
                            title: "",
                            activeFiltersCount: medicalRecordsViewModel.activeFilters.count,
                            showMenuButton: true,
                            hideFilterAddButtoms: medicalRecordsViewModel.filesByYear.isEmpty,
                            showBackButton: false
                        )
                        .sheet(isPresented: $subscriptionViewModel.showSubscriptionSheet) {
                            SubscriptionSheetView(showSheet: $subscriptionViewModel.showSubscriptionSheet)
                                .presentationDragIndicator(.visible)
                                .environmentObject(subscriptionViewModel)
                        }
                    }
                    
                    if medicalRecordsViewModel.showSearchBar || medicalRecordsViewModel.isSearchActive {
                        SearchBarView(
                            searchText: $medicalRecordsViewModel.searchText,
                            isSearching: $medicalRecordsViewModel.isSearching,
                            isSearchActive: $medicalRecordsViewModel.isSearchActive,
                            showCancelButton: false,
                            backgroundColor: Color.white,
                            placeholderText: "search_placeholder".localized,
                            cornerRadius: 25
                        )
                        .focused($isSearchFieldFocused)
                        .padding(.top)
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                        .zIndex(1)
                        .onChange(of: medicalRecordsViewModel.searchText) { newValue in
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
                    
                    if medicalRecordsViewModel.filesByYear.isEmpty {
                        EmptyStatePlaceholderView(
                            imageName: "emptyStateMD",
                            title: medicalRecordsViewModel.searchText.isEmpty ? "no_health_records".localized : "no_search_results".localized,
                            subtitle: "no_health_records_subtitle".localized,
                            buttonTitle: "add_medical_record".localized
                        ) {
                            createMedicalRecordViewModel.isShowingNewRecordView = true
                        }
                    } else {
                        ScrollViewReader { proxy in
                            Text("Health Records".localized)
                                .font(.system(size: 32, weight: .bold))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading)
                                .padding(.top, 16)
                            ScrollView {
                                ScrollOffsetTracker(
                                    scrollOffset: $medicalRecordsViewModel.scrollOffset,
                                    showSearchBar: $medicalRecordsViewModel.showSearchBar,
                                    isSearchActive: $medicalRecordsViewModel.isSearchActive
                                )
                                
                                ForEach(medicalRecordsViewModel.filesByYear, id: \.year) { yearGroup in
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

                                                
                                                if let sortBy = medicalRecordsViewModel.sortBy {
                                                    SortLabelView(file: file, sortBy: sortBy)
                                                }
                                                MedicalRecordRowView(file: file, openMedecalRecordsView: $openMedecalRecordsView,    onExploreAIComplete: onExploreAIComplete)
                                                    .contextMenu {
                                                        CustomMenuView(
                                                            isMenuVisible: Binding(
                                                                get: { selectedFile != nil },
                                                                set: { if !$0 { selectedFile = nil } }
                                                            ),
                                                            onExploreAI: {
                                                                Task {
                                                                    await handleExploreAI(fileIds: [file.id], records: [file])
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
                                                                createMedicalRecordViewModel.isEditingRecord = true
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
                        destination: NewMedicalRecordView(isPresentedAsSheet: isPresentedAsSheet),
                        isActive: $createMedicalRecordViewModel.isShowingNewRecordView,
                        label: { EmptyView() }
                    )
                    .hidden()
                    
                    NavigationLink(
                        destination: NewMedicalRecordView(isEditMode: true, isPresentedAsSheet: isPresentedAsSheet),
                        isActive: $createMedicalRecordViewModel.isEditingRecord,
                        label: { EmptyView() }
                    )
                    .hidden()
                }
                .background(Color.background)
                .animation(.easeInOut(duration: 0.3), value: medicalRecordsViewModel.showSearchBar)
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
                .sheet(isPresented: $medicalRecordsViewModel.showSortFilter) {
                    MedicalRecordFilterView(isPresented: $medicalRecordsViewModel.showSortFilter)
                        .presentationDetents(isCompactHeight ? [] : [.fraction(0.75)])
                }
                if medicalRecordsViewModel.isLoading {
                    CustomProgressView()
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea()
                }
                if showToast {
                    ToastView(toast: Toast(message: "new_record_added".localized, type: .addNewRecords), isShowing: $showToast)
                        .padding(.top, 70)
                }
                AccountOverlayView(isShown: $navigationManager.showAccountView)
            }
        }
        .onDisappear {
            medicalRecordsViewModel.activeFilters = .init()
            medicalRecordsViewModel.resetFilters()
        }
    }
    
    @MainActor
    func handleExploreAI(fileIds: [String], records: [MedicalRecord]? = nil) async {
        guard let user = userViewModel.user,
              let chatId = chatViewModel.chat?.id else {
            return
        }
        records?.forEach { medicalRecordsViewModel.upsertRecord($0) }
        chatViewModel.skipNextRefreshChatData = true
        chatViewModel.scrollToBottomRequested = true
        onExploreAIComplete?()
        let originalId = UUID().uuidString
        let ownerId = await chatViewModel.resolveOwnerId(for: chatId)
        let newMessage = ChatDataMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: user.id,
            content: nil,
            medicalRecords: fileIds,
            isUser: true,
            createdAt: Date(),
            originalId: originalId,
            owner: ownerId
        )

        chatViewModel.messagesData.append(newMessage)
        await chatViewModel.persistMessagesToLocal([newMessage])
        await chatViewModel.saveMessageToDatabase(newMessage.toChatMessage())
        openMedecalRecordsView = false
        medicalRecordsViewModel.selectedMedicalRecordIds.removeAll()

        await chatViewModel.sendMessageStream(
            chatId: chatId,
            message: nil,
            userId: user.id,
            files: nil,
            medicalRecords: fileIds,
            originalId: originalId
        )
    }
}
