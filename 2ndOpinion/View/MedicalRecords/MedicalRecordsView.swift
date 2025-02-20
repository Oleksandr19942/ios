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
    
    @State private var records: [MedicalRecord]
    
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    
    @State private var selectedRecord: MedicalRecord? = nil
    @State private var isMenuVisible = false
    
    init(openMedecalRecordsView: Binding<Bool>, records: [MedicalRecord] = MedicalRecordsView.mockRecords) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self._records = State(initialValue: records)
    }
    
    var body: some View {
        ZStack {
            VStack {
                MedicalRecordsHeaderView(openMedecalRecordsView: $openMedecalRecordsView, action: {
                    
                })
                
                SearchBarView(
                    searchText: $searchText,
                    isSearching: $isSearching,
                    isSearchActive: $isSearchActive,
                    showCancelButton: false,
                    backgroundColor: Color.grey242,
                    placeholderText: "Search test results",
                    cornerRadius: 16
                )
                
                List {
                    ForEach(records
                        .reduce(into: [String: [MedicalRecord]]()) { result, record in
                            result[record.date, default: []].append(record)
                        }
                        .keys
                        .sorted(by: >), id: \.self) { date in
                            Section(header: DateHeaderView(dateText: date)
                                .listRowInsets(EdgeInsets())
                            ) {
                                ForEach(records.filter { $0.date == date }) { record in
                                    MedicalRecordRowView(record: record, isMenuVisible: $isMenuVisible, selectedRecord: $selectedRecord)
                                }
                            }
                        }
                }
                .listStyle(.plain)
                
                if !fileListViewModel.files.isEmpty {
                    VStack {
                        Text(fileListViewModel.files.description)
                            .font(.headline)
                            .padding(.top)
                        
             
                    }
                }

            }
            .background(Color(.white))
            .edgesIgnoringSafeArea(.bottom)
            if isMenuVisible, let record = selectedRecord {
                CustomMenuView(record: record, isMenuVisible: $isMenuVisible)
                    .transition(.opacity.combined(with: .scale))
                    .zIndex(1)
            }
        }
        .onAppear {
            if let chat = chatViewModel.chat {
                let chatId = chat.id
                print("Fetching files for chatId: \(chatId)")
                Task {
                    await fileListViewModel.fetchFiles(byChatId: chatId)
                }
            } else {
                print("Chat is missing.")
            }
        }
    }
}

// MARK: - Mock Data
extension MedicalRecordsView {
    static let mockRecords: [MedicalRecord] = [
        MedicalRecord(icon: "doc.text", title: "X-Ray Scan", category: "Medical Test", date: "Sep 17"),
        MedicalRecord(icon: "doc.richtext", title: "X-Ray Images", category: "Diagnosis", date: "Sep 16"),
        MedicalRecord(icon: "waveform", title: "Physician Recording", category: "Medical Test", date: "Oct 11"),
        MedicalRecord(icon: "tablecells", title: "Diagnosis Probability", category: "Treatment", date: "Oct 11"),
        MedicalRecord(icon: "text.book.closed", title: "Physical Results", category: "Other", date: "Oct 11")
    ]
}

import SwiftUI

struct MedicalRecord: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let category: String
    let date: String
}

#Preview {
    MedicalRecordsView(openMedecalRecordsView: .constant(true), records: MedicalRecordsView.mockRecords)
}
