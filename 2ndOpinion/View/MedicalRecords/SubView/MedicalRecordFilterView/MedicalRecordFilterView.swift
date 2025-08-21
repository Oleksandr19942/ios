//
//  MedicalRecordFilterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

struct MedicalRecordFilterView: View {
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @Binding var isPresented: Bool
    @Binding var sortBy: SortOption?
    
    @State private var selectedAttachments: Set<AttachmentType> = []
    @State private var notesFilter: Bool? = nil
    @State private var startDate: Date? = nil
    @State private var endDate: Date? = nil
    @State private var selectedSpecialty: String = ""
    
    var body: some View {
        NavigationStack {
            VStack() {
                Text("Sort & Filter".localized)
                    .customFont(style: TypographyStyle.h5Bold)
                    .padding(.top)
                
                VStack() {
                    Text("Sort by".localized)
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
                                Text(option.rawValue.localized)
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
                
                VStack {
                    NavigationLink(
                        destination: SpecialtySelectionView(
                            initialSpecialty: selectedSpecialty,
                            onSave: { selected in
                                self.selectedSpecialty = selected
                            },
                            showSearch: false,
                            showApplyButton: true,
                            shouldShowUnsavedChangesAlert: false
                        )
                        .padding(.top)
                    ) {
                        FilterRowLabel(text: "Specialty".localized, value: selectedSpecialtyText)
                    }
                    Divider()
                    
                    NavigationLink(destination: AttachmentsFilterView(selectedTypes: $selectedAttachments)) {
                        FilterRowLabel(text: "Attachments".localized, value: selectedAttachmentsText)
                    }
                    Divider()
                    
                    NavigationLink(destination: NotesFilterView(withNotes: $notesFilter)) {
                        FilterRowLabel(text: "Notes".localized, value: notesFilterText)
                    }
                    Divider()
                        .background(Color(.grey242))
                    
                    NavigationLink(
                        destination: CalendarFilterView(
                            isPresented: $isPresented,
                            startDate: $startDate,
                            endDate: $endDate
                        )
                    ) {
                        FilterRowLabel(text: "Select Date".localized, value: Date.formattedRange(start: startDate, end: endDate))
                    }
                }
                
                Spacer()
                ApplyButton(isEnabled: hasActiveFilters) {
                    Task {
                        guard let user = userViewModel.user else { return }
                        
                        let isAttachment: Bool? = {
                            if selectedAttachments.contains(.noAttachments) {
                                return false
                            } else if !selectedAttachments.isEmpty {
                                return true
                            } else {
                                return nil
                            }
                        }()
                        
                        medicalRecordsViewModel.activeFilters = .init(
                            sortBy: sortBy,
                            hasNotes: notesFilter,
                            hasAttachment: isAttachment,
                            startDate: startDate,
                            endDate: endDate,
                            specialty: selectedSpecialty
                        )
                        
                        if sortBy != nil {
                            await medicalRecordsViewModel.fetchMedicalRecordsSorted(
                                userId: user.id,
                                sortBy: sortBy
                            )
                        } else {
                            await medicalRecordsViewModel.searchMedicalRecords(
                                userId: user.id,
                                query: selectedSpecialty.isEmpty ? nil : selectedSpecialty,
                                from: startDate,
                                to: endDate,
                                limit: nil,
                                isNotes: notesFilter,
                                isAttachment: isAttachment
                            )
                        }
                        isPresented = false
                    }
                }
            }
            .padding(.horizontal)
            .background(Color(.systemBackground))
            .cornerRadius(20)
        }
    }
    
    private var selectedAttachmentsText: String? {
        let count = selectedAttachments.count
        return count > 0 ? "\(count)" : nil
    }
    
    private var notesFilterText: String? {
        if notesFilter != nil {
            return "1"
        }
        return nil
    }
    
    private var hasActiveFilters: Bool {
        return sortBy != nil ||
        !selectedAttachments.isEmpty ||
        notesFilter != nil ||
        startDate != nil ||
        endDate != nil ||
        !selectedSpecialty.isEmpty
    }
    
    private var selectedSpecialtyText: String? {
        return selectedSpecialty.isEmpty ? nil : selectedSpecialty
    }
}

#Preview {
    MedicalRecordFilterView(
        isPresented: .constant(true),
        sortBy: .constant(SortOption.recordDate)
    )
}
