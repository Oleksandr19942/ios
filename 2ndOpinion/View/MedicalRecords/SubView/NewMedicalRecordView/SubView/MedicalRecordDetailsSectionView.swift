//
//  MedicalRecordDetailsSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.06.2025.
//

import SwiftUI

struct MedicalRecordDetailsSectionView: View {
    @ObservedObject var viewModel: CreateMedicalRecordViewModel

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
                value: viewModel.title.isEmpty ? "Not Set" : viewModel.title,
                isNavigatable: true,
                onRowTap: {
                    fieldToEdit = "Title"
                    isEditingField = true
                    withAnimation {
                        showDatePicker = false
                        showOptions = false
                    }
                },
                shouldTruncate: true
            )

            Divider().frame(maxWidth: .infinity).background(Color.grey224)

            UserDetailRowView(
                label: "Date of Record",
                value: DateFormatterHelper.formattedDateMedium(viewModel.selectedDate),
                isNavigatable: true,
                onRowTap: {
                    withAnimation {
                        showDatePicker.toggle()
                        isFocused = false
                        showOptions = false
                    }
                },
                shouldTruncate: true
            )

            if showDatePicker {
                DatePicker("", selection: $viewModel.selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .onChange(of: viewModel.selectedDate) { _ in
                        withAnimation { showDatePicker = false }
                    }
            }

            Divider().frame(maxWidth: .infinity).background(Color.grey224)

            UserDetailRowView(
                label: "Specialty",
                value: viewModel.specialty.isEmpty ? "Not Set" : viewModel.specialty,
                isNavigatable: true,
                onRowTap: {
                    isEditingSpecialty = true
                    withAnimation {
                        showDatePicker = false
                        showOptions = false
                    }
                },
                shouldTruncate: true
            )

            Divider().frame(maxWidth: .infinity).background(Color.grey224)

            UserDetailRowView(
                label: "Reason",
                value: viewModel.reason.isEmpty ? "Not Set" : viewModel.reason,
                isNavigatable: true,
                onRowTap: {
                    fieldToEdit = "Reason"
                    isEditingField = true
                    withAnimation {
                        showDatePicker = false
                        showOptions = false
                    }
                },
                shouldTruncate: true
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
