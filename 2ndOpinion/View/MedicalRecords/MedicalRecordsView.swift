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
    
    init(openMedecalRecordsView: Binding<Bool>, records: [MedicalRecord] = MedicalRecordsView.mockRecords) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self._records = State(initialValue: records)
    }
    
    var body: some View {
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
                                MedicalRecordRowView(record: record)
                            }
                        }
                    }
            }
            .listStyle(.plain)
            Spacer()
        }
        .background(Color(.white))
        .edgesIgnoringSafeArea(.bottom)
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

struct DateHeaderView: View {
    let dateText: String
    
    var body: some View {
        Text(dateText)
            .font(.system(size: 17, weight: .regular))
            .foregroundColor(.primary)
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.grey242)
    }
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
                print("Options tapped for \(record.title)")
            }) {
                Image(systemName: "ellipsis")
                    .foregroundColor(.gray)
            }
            .frame(width: 40, height: 40)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            print("Tapped on row for \(record.title)")
        }
    }
}

import SwiftUI

struct MedicalRecordsHeaderView: View {
    @Binding var openMedecalRecordsView: Bool
    var action: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            BackButtonView(dismiss: { openMedecalRecordsView = false })
            Spacer()
            Button(action: {
                action?()
            }) {
                Text("Add")
                    .foregroundColor(Color(hex: "#2B99D2"))
                    .padding(.trailing)
            }
        }
        .overlay(
            Text("Medical Records")
                .font(.headline)
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .center)
        )
    }
}
