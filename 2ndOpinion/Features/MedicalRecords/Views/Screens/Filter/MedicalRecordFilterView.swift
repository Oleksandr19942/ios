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
                    .customFont(style: .h5Bold)
                    .padding(.top, 24)
                
                VStack() {
                    Text("Sort by".localized)
                        .customFont(style: .bodyLMedium)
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
                                    .customFont(style: .bodyLRegular)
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
                        medicalRecordsViewModel.applyFilters(userId: user.id)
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
