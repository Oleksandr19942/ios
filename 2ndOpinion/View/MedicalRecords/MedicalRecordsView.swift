//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI

struct MedicalRecordsView: View {
    private static let headerTopSpacing: CGFloat = 8
    private static let topContentInset: CGFloat = 64

    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    @EnvironmentObject var attachmentViewModel: AttachmentManager
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Binding var openMedecalRecordsView: Bool
    @Binding var isSelectionMode: Bool
    var onExploreAIComplete: (() -> Void)?
    let isOpenedFromSheet: Bool
    var isPresentedAsSheet: Bool = false
    var additionalTopPadding: CGFloat = 0
    
    @State private var showToast = false
    @State private var selectedFile: String?
    @State private var isProcessing = false
    @FocusState private var isSearchFieldFocused: Bool
    let isCompactHeight = UIScreen.main.bounds.height < 700
    @Namespace private var accountOverlayNamespace
    
    init(
        openMedecalRecordsView: Binding<Bool>,
        isSelectionMode: Binding<Bool>? = nil,
        isOpenedFromSheet: Bool = false,
        isPresentedAsSheet: Bool = false,
        additionalTopPadding: CGFloat = 0,
        onExploreAIComplete: (() -> Void)? = nil
    ) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self._isSelectionMode = isSelectionMode ?? .constant(false)
        self.isOpenedFromSheet = isOpenedFromSheet
        self.isPresentedAsSheet = isPresentedAsSheet
        self.additionalTopPadding = additionalTopPadding
        self.onExploreAIComplete = onExploreAIComplete
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                contentView

                headerOverlay
                    .zIndex(1)

                subscriptionPresenter

                if medicalRecordsViewModel.isLoading || isProcessing {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    CustomProgressView()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea()
                }
                if showToast {
                    ToastView(toast: Toast(message: "new_record_added".localized, type: .addNewRecords), isShowing: $showToast)
                        .padding(.top, 70)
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
            .padding(.top, additionalTopPadding)
            .background(Color.background)
            .animation(.easeInOut(duration: 0.3), value: medicalRecordsViewModel.isSearchActive)
            .sheet(isPresented: $medicalRecordsViewModel.showSortFilter) {
                MedicalRecordFilterView(isPresented: $medicalRecordsViewModel.showSortFilter)
                    .presentationDetents(isCompactHeight ? [] : [.fraction(0.75)])
            }
            .onChange(of: createMedicalRecordViewModel.didCreateRecord) { newValue in
                if newValue {
                    Task {
                        if let user = userViewModel.user {
                            await medicalRecordsViewModel.fetchMedicalRecords(userId: user.id)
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
            .onChange(of: medicalRecordsViewModel.isSearchActive) { _, isActive in
                if isActive {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        navigationManager.isMedicalRecordsSearchPresented = true
                    }
                } else {
                    // Wait for keyboard dismiss animation before showing the tab bar again.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            navigationManager.isMedicalRecordsSearchPresented = false
                        }
                    }
                }
            }
            .onAppear {
                navigationManager.isMedicalRecordsSearchPresented = medicalRecordsViewModel.isSearchActive
            }
        }
        .onDisappear {
            navigationManager.isMedicalRecordsSearchPresented = false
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

    private var contentView: some View {
        Group {
            if medicalRecordsViewModel.filesByYear.isEmpty {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: Self.topContentInset)

                    EmptyStatePlaceholderView(
                        imageName: "emptyStateMD",
                        title: medicalRecordsViewModel.searchText.isEmpty ? "no_health_records".localized : "no_search_results".localized,
                        subtitle: "no_health_records_subtitle".localized,
                        buttonTitle: "add_medical_record".localized
                    ) {
                        createMedicalRecordViewModel.isShowingNewRecordView = true
                    }

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            } else {
                ScrollView {
                    Color.clear
                        .frame(height: Self.topContentInset)

                    Text("Health Records".localized)
                        .font(.system(size: 32, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading)
                        .padding(.top, 16)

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

                                    MedicalRecordRowView(file: file, openMedecalRecordsView: $openMedecalRecordsView, onExploreAIComplete: onExploreAIComplete)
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
                                                        isProcessing = true
                                                        await medicalRecordsViewModel.removeAllAttachments(from: file.id)
                                                        await medicalRecordsViewModel.removeMedicalRecord(by: file.id)
                                                        isProcessing = false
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
            }
        }
    }

    private var headerOverlay: some View {
        Group {
            if !isOpenedFromSheet && medicalRecordsViewModel.isSearchActive {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: Self.headerTopSpacing)

                    SearchBarView(
                        searchText: $medicalRecordsViewModel.searchText,
                        isSearching: $medicalRecordsViewModel.isSearching,
                        isSearchActive: $medicalRecordsViewModel.isSearchActive,
                        showCancelButton: true,
                        backgroundColor: .clear,
                        placeholderText: "search_placeholder".localized,
                        cornerRadius: 25
                    )
                    .focused($isSearchFieldFocused)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            isSearchFieldFocused = true
                        }
                    }
                }
            } else if isOpenedFromSheet {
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
                    saveButtonTitle: "done".localized,
                    accountOverlayNamespace: accountOverlayNamespace
                )
            } else {
                MedicalRecordsHeaderView(
                    openMedecalRecordsView: $openMedecalRecordsView,
                    actionSearchRecords: medicalRecordsViewModel.filesByYear.isEmpty ? nil : {
                        withAnimation(.spring()) {
                            medicalRecordsViewModel.isSearchActive = true
                        }
                    },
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
                    showBackButton: false,
                    accountOverlayNamespace: accountOverlayNamespace
                )
            }
        }
        .background(alignment: .top) {
            if !isOpenedFromSheet {
                DirectionalBlurView(edge: .top)
                    .frame(height: UIApplication.topSafeAreaInset + 84)
                    .offset(y: -UIApplication.topSafeAreaInset)
            }
        }
    }

    @ViewBuilder
    private var subscriptionPresenter: some View {
        if !isOpenedFromSheet {
            Color.clear
                .sheet(isPresented: $subscriptionViewModel.showSubscriptionSheet) {
                    SubscriptionSheetView(showSheet: $subscriptionViewModel.showSubscriptionSheet)
                        .environmentObject(subscriptionViewModel)
                }
        }
    }
}
