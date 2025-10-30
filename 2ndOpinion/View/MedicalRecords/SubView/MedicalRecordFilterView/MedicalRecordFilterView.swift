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
                            if medicalRecordsViewModel.sortBy == option {
                                medicalRecordsViewModel.sortBy = nil
                            } else {
                                medicalRecordsViewModel.sortBy = option
                            }
                        } label: {
                            HStack {
                                Text(option.rawValue.localized)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: medicalRecordsViewModel.sortBy == option ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(medicalRecordsViewModel.sortBy == option ? .blue43 : .gray)
                            }
                            .frame(height: 36)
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
                            initialSpecialty: medicalRecordsViewModel.selectedSpecialty,
                            onSave: { selected in
                                self.medicalRecordsViewModel.selectedSpecialty = selected
                            },
                            showSearch: false,
                            showApplyButton: true,
                            shouldShowUnsavedChangesAlert: false
                        )
                        .padding(.top)
                    ) {
                        FilterRowLabel(text: "Specialty".localized, value: medicalRecordsViewModel.selectedSpecialtyText)
                    }
                    Divider()
                    
                    NavigationLink(destination: AttachmentsFilterView(selectedTypes: $medicalRecordsViewModel.selectedAttachments)) {
                        FilterRowLabel(text: "Attachments".localized, value: medicalRecordsViewModel.selectedAttachmentsText)
                    }
                    Divider()
                    
                    NavigationLink(destination: NotesFilterView(withNotes: $medicalRecordsViewModel.notesFilter)) {
                        FilterRowLabel(text: "Notes".localized, value: medicalRecordsViewModel.notesFilterText)
                    }
                    Divider()
                        .background(Color(.grey242))
                    
                    NavigationLink(
                        destination: CalendarFilterView(
                            isPresented: $isPresented,
                            startDate: $medicalRecordsViewModel.startDate,
                            endDate: $medicalRecordsViewModel.endDate
                        )
                    ) {
                        FilterRowLabel(text: "Select Date".localized, value: Date.formattedRange(start: medicalRecordsViewModel.startDate, end: medicalRecordsViewModel.endDate))
                    }
                }
                
                Spacer()
                ApplyButton(isEnabled: medicalRecordsViewModel.hasActiveFilters) {
                    Task {
                        guard let user = userViewModel.user else { return }
                        
                        let isAttachment: Bool? = {
                            if medicalRecordsViewModel.selectedAttachments.contains(.noAttachments) {
                                return false
                            } else if !medicalRecordsViewModel.selectedAttachments.isEmpty {
                                return true
                            } else {
                                return nil
                            }
                        }()
                        
                        medicalRecordsViewModel.activeFilters = .init(
                            sortBy: medicalRecordsViewModel.sortBy,
                            hasNotes: medicalRecordsViewModel.notesFilter,
                            hasAttachment: isAttachment,
                            startDate: medicalRecordsViewModel.startDate,
                            endDate: medicalRecordsViewModel.endDate,
                            specialty: medicalRecordsViewModel.selectedSpecialty
                        )
                        
                        if let sort = medicalRecordsViewModel.sortBy {
                            await medicalRecordsViewModel.fetchMedicalRecordsSorted(
                                userId: user.id,
                                sortBy: sort
                            )
                        } else {
                            await medicalRecordsViewModel.searchMedicalRecords(
                                userId: user.id,
                                query: medicalRecordsViewModel.selectedSpecialty.isEmpty ? nil : medicalRecordsViewModel.selectedSpecialty,
                                from: medicalRecordsViewModel.startDate,
                                to: medicalRecordsViewModel.endDate,
                                limit: nil,
                                isNotes: medicalRecordsViewModel.notesFilter,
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
}

#Preview {
    MedicalRecordFilterView(
        isPresented: .constant(true)
    )
}
