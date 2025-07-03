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
                label: "Title",
                value: createMedicalRecordViewModel.title.isEmpty ? "Not Set" : createMedicalRecordViewModel.title,
                alwaysShowImage:  createMedicalRecordViewModel.title.isEmpty,
                isNavigatable: true,
                onRowTap: {
                    if showOptions {
                        withAnimation {
                            showOptions = false
                        }
                    } else {
                        fieldToEdit = "Title"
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
                label: "Date of Record",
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
                label: "Specialty",
                value: createMedicalRecordViewModel.specialty.isEmpty ? "Not Set" : createMedicalRecordViewModel.specialty,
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
                label: "Reason",
                value: createMedicalRecordViewModel.reason.isEmpty ? "Not Set" : createMedicalRecordViewModel.reason,
                alwaysShowImage: createMedicalRecordViewModel.reason.isEmpty,
                isNavigatable: true,
                onRowTap: {
                    if showOptions {
                        withAnimation {
                            showOptions = false
                        }
                    } else {
                        fieldToEdit = "Reason"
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
