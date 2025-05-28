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
            Color(hex: "#F6F6F6").ignoresSafeArea()
            VStack {
                MedicalRecordsHeaderView(
                    openMedecalRecordsView: $openMedecalRecordsView,
                    action: {},
                    openSideBar: openSideBar,
                    title: "Medical Records",
                    rightImage: Image(.addMedicalRecordBlue)
                )
                
                SearchBarView(
                    searchText: $searchText,
                    isSearching: $isSearching,
                    isSearchActive: $isSearchActive,
                    showCancelButton: false,
                    backgroundColor: Color.grey242,
                    placeholderText: "Search test results",
                    cornerRadius: 16
                )
                .padding(.top, 8)
                .onChange(of: searchText) { newValue in
                    Task {
                        await fileListViewModel.fetchFiles(
                            byChatId: chatViewModel.chat?.id ?? "",
                            query: newValue.isEmpty ? nil : newValue,
                            limit: nil
                        )
                    }
                }
                
                MedicalFileListView()
                
                Spacer()
            }
        }
        .onAppear {
            if let chat = chatViewModel.chat {
                let chatId = chat.id
                Task {
                    await fileListViewModel.fetchFiles(byChatId: chatId)
                }
            } else {
                print("Chat is missing.")
            }
        }
    }
}
