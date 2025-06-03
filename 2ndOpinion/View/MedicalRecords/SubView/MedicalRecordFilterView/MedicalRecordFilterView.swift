//
//  MedicalRecordFilterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

enum AttachmentType: String, CaseIterable, Identifiable {
    case media = "Media"
    case files = "Files"
    case audioRecords = "Audio records"
    case noAttachments = "No attachments"
    
    var id: String { self.rawValue }
}

enum SortOption: String, CaseIterable {
    case recordDate = "Record date"
    case recordTitle = "Record title"
}


struct MedicalRecordFilterView: View {
    @Binding var isPresented: Bool
    @State private var sortBy: SortOption? = nil
    
    @State private var selectedAttachments: Set<AttachmentType> = []
    @State private var notesFilter: Bool? = nil
    
    var body: some View {
        NavigationStack {
            VStack() {
                Text("Sort & Filter")
                    .customFont(style: TypographyStyle.h5Bold)
                    .padding(.top)
                
                VStack() {
                    Text("Sort by")
                        .customFont(style: TypographyStyle.bodyLMedium)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 12)
                    
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Button {
                            if sortBy == option {
                                sortBy = nil
                            } else {
                                sortBy = option
                            }
                        } label: {
                            HStack {
                                Text(option.rawValue)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: sortBy == option ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(sortBy == option ? .blue43 : .gray)
                            }
                            .frame(height: 44)
                        }
                        
                        if option == SortOption.allCases.last {
                            Divider()
                                .background(Color(.grey242))
                        }
                    }
                }
                
                VStack() {
                    NavigationLink(destination: AttachmentsFilterView(selectedTypes: $selectedAttachments)) {
                        rowLabel("Attachments")
                    }
                    Divider()
                    
                    NavigationLink(destination: NotesFilterView(withNotes: $notesFilter)) {
                        rowLabel("Notes")
                    }
                    Divider()
                        .background(Color(.grey242))
                    
                    NavigationLink(destination: CalendarFilterView(isPresented: $isPresented)) {
                        rowLabel("Select Date")
                    }
                }
                
                Spacer()
                ApplyButton(isEnabled: sortBy != nil) {
                    isPresented = false
                }
            }
            .padding(.horizontal)
            .background(Color(.systemBackground))
            .cornerRadius(20)
        }
    }
    
    private func rowLabel(_ text: String) -> some View {
        HStack {
            Text(text)
                .customFont(style: TypographyStyle.bodyLMedium)
                .foregroundColor(.primary)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .frame(height: 44)
        .contentShape(Rectangle())
    }
}

#Preview {
    MedicalRecordFilterView(isPresented: .constant(true))
}
