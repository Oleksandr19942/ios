//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI

struct MedicalRecordsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @Binding var openMedecalRecordsView: Bool
    var openSideBar: (() -> Void)?
    
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @State private var isMenuVisible = false
    @State private var showSortFilter = false
    @State private var selectedFile: FileDataModel?
    @State private var showSearchBar = false
    @State private var scrollOffset: CGFloat = 0
    
    init(openMedecalRecordsView: Binding<Bool>, openSideBar: (() -> Void)? = nil) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self.openSideBar = openSideBar
    }
    
    var body: some View {
        VStack {
            MedicalRecordsHeaderView(
                openMedecalRecordsView: $openMedecalRecordsView,
                actionAddNewRecords: {},
                actionFilteRecords: { showSortFilter = true },
                openSideBar: openSideBar,
                title: "Medical Records"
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
                ScrollViewReader { proxy in
                    ScrollView {
                        ScrollOffsetTracker(
                            scrollOffset: $scrollOffset,
                            showSearchBar: $showSearchBar,
                            isSearchActive: $isSearchActive
                        )
                        
                        ForEach(filesByDay, id: \.date) { day in
                            Section {
                                ForEach(day.files, id: \.id) { file in
                                    MedicalRecordRowView(file: file)
                                        .contextMenu {
                                            CustomMenuView(
                                                isMenuVisible: Binding(
                                                    get: { selectedFile != nil },
                                                    set: { if !$0 { selectedFile = nil } }
                                                ),
                                                file: file.id,
                                                onDelete: {
                                                    
                                                }
                                            )
                                        }
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                        )
                                        .padding(.horizontal)
                                }
                            } header: {
                                DateHeaderView(dateText: DateFormatterHelper.formattedDate(day.date))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .coordinateSpace(name: "scroll")
                }
            }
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
        .sheet(isPresented: $showSortFilter) {
            MedicalRecordFilterView(isPresented: $showSortFilter)
                .presentationDetents([.fraction(0.65)])
                .presentationDragIndicator(.visible)
        }
    }
    
    var filesByDay: [(date: Date, files: [MedicalRecord])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: medicalRecordsViewModel.searchResults) { record -> Date in
            guard let date = record.createdAt?.foundationDate else { return Date.distantPast }
            return calendar.startOfDay(for: date)
        }
        return grouped.map { (date: $0.key, files: $0.value) }
            .sorted { $0.date > $1.date }
    }
}
