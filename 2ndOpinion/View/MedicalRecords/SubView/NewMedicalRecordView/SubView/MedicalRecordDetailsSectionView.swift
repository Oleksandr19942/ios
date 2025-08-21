//
//  MedicalRecordDetailsSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.06.2025.
//

import SwiftUI

struct MedicalRecordDetailsSectionView: View {
    @EnvironmentObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    @Binding var showDatePicker: Bool
    @FocusState.Binding var isFocused: Bool
    @Binding var showOptions: Bool
    @Binding var fieldToEdit: String?
    @Binding var isEditingField: Bool
    @Binding var isEditingSpecialty: Bool

    var body: some View {
        VStack(spacing: 16) {
            UserDetailRowView(
                label: "title".localized,
                value: createMedicalRecordViewModel.title.isEmpty ? "title_not_set".localized : createMedicalRecordViewModel.title,
                alwaysShowImage:  createMedicalRecordViewModel.title.isEmpty,
                isNavigatable: true,
                onRowTap: {
                    if showOptions {
                        withAnimation {
                            showOptions = false
                        }
                    } else {
                        fieldToEdit = "title".localized
                        isEditingField = true
                        withAnimation {
                            showDatePicker = false
                            showOptions = false
                        }
                    }
                }
            )

            Divider().frame(maxWidth: .infinity).background(Color.grey224)

            UserDetailRowView(
                label: "date_of_record".localized,
                value: DateFormatterHelper.formattedDateMedium(createMedicalRecordViewModel.selectedDate),
                isNavigatable: true,
                onRowTap: {
                    if showOptions {
                        withAnimation {
                            showOptions = false
                        }
                    } else {
                        withAnimation {
                            showDatePicker.toggle()
                            isFocused = false
                            showOptions = false
                        }
                    }
                }
            )

            if showDatePicker {
                DatePicker("", selection: $createMedicalRecordViewModel.selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(.blue43)
            }

            Divider().frame(maxWidth: .infinity).background(Color.grey224)

            UserDetailRowView(
                label: "specialty".localized,
                value: createMedicalRecordViewModel.specialty.isEmpty ? "title_not_set".localized : createMedicalRecordViewModel.specialty,
                alwaysShowImage: createMedicalRecordViewModel.specialty.isEmpty,
                isNavigatable: true,
                onRowTap: {
                    if showOptions {
                        withAnimation {
                            showOptions = false
                        }
                    } else {
                        isEditingSpecialty = true
                        withAnimation {
                            showDatePicker = false
                            showOptions = false
                            isFocused = false
                        }
                    }
                }
            )

            Divider().frame(maxWidth: .infinity).background(Color.grey224)

            UserDetailRowView(
                label: "reason".localized,
                value: createMedicalRecordViewModel.reason.isEmpty ? "reason_not_set".localized : createMedicalRecordViewModel.reason,
                alwaysShowImage: createMedicalRecordViewModel.reason.isEmpty,
                isNavigatable: true,
                onRowTap: {
                    if showOptions {
                        withAnimation {
                            showOptions = false
                        }
                    } else {
                        fieldToEdit = "reason".localized
                        isEditingField = true
                        withAnimation {
                            showDatePicker = false
                            showOptions = false
                            isFocused = false
                        }
                    }
                }
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.grey224, lineWidth: 1)
                .background(Color.white.cornerRadius(12))
        )
        .padding(.horizontal)
        .padding(.top, 8)
    }
}
