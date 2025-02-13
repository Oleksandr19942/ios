//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI

struct MedicalRecordsView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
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
            }
            .background(Color(.white))
            .edgesIgnoringSafeArea(.bottom)
            if isMenuVisible, let record = selectedRecord {
                CustomMenuView(record: record, isMenuVisible: $isMenuVisible)
                    .transition(.opacity.combined(with: .scale))
                    .zIndex(1)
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

import SwiftUI

struct MedicalRecordRowView: View {
    let record: MedicalRecord
    @Binding var isMenuVisible: Bool
    @Binding var selectedRecord: MedicalRecord?
    
    var body: some View {
        HStack {
            Image(systemName: record.icon)
                .resizable()
                .frame(width: 40, height: 40)
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(record.title)
                    .font(.body)
                    .foregroundColor(.black)
                
                Text("\(record.category) • \(record.date)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedRecord = record
                    isMenuVisible.toggle()
                }
            }) {
                Image(systemName: "ellipsis")
                    .foregroundColor(.gray)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            print("Tapped on row for \(record.title)")
        }
    }
}

struct CustomMenuView: View {
    let record: MedicalRecord
    @Binding var isMenuVisible: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CustomMenuButton(
                title: "Share",
                icon: "ic_share",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    print("Share tapped for \(record.title)")
                },
                foregroundColor: .primary
            )
            
            Divider()
            
            CustomMenuButton(
                title: "Edit",
                icon: "edit_documents",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    print("Edit tapped for \(record.title)")
                },
                foregroundColor: .primary
            )
            
            Divider()
                .frame(height: 5)
                .background(Color.grey242)
            
            CustomMenuButton(
                title: "Delete",
                icon: "ic_trash_red",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    print("Delete tapped for \(record.title)")
                },
                foregroundColor: .red
            )
        }
        .frame(width: 200)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(radius: 5)
        .offset(x: 0, y: 40)
    }
}

