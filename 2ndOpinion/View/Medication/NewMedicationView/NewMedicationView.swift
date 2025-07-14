//
//  NewMedicationView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct NewMedicationView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    var onSave: (MedicationInfoType) -> Void
    var editingIndex: Int? = nil

    var body: some View {
        ZStack {
            VStack {
                MedicationsHeaderView(title: "New Medication", showDone: true, onBack: {
                    dismiss()
                }, onDone: {
                    Task {
                        guard let user = userViewModel.user else { return }
                        await medicationInfoViewModel.saveMedication(for: user.id, editingIndex: editingIndex)
                        dismiss()
                    }
                },isFormValid: medicationInfoViewModel.isFormValid)
                
                ZStack(alignment: .bottomTrailing) {
                    Image("medicalImage")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 96, height: 96)

                    Button(action: {
                        print("Button tapped")
                    }) {
                        Image("editImage")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 35, height: 35)
                    }
                }
                .frame(width: 96, height: 96)
                .padding(.top)

                VStack(spacing: 0) {
                    textFieldRow(title: "Name", text: $medicationInfoViewModel.name)
                    divider

                    textFieldRow(title: "Strength", text: $medicationInfoViewModel.strength, keyboardType: .decimalPad)
                    divider
                }
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.top, 16)

                VStack(spacing: 0) {
                    navigationLinkRow(title: "Medication unit", selection: $medicationInfoViewModel.unit, options: ["Not set", "mg", "mcg", "g", "ml", "%"])
                    divider

                    navigationLinkRow(title: "Form", selection: $medicationInfoViewModel.form, options: ["Capsule", "Tablet", "Liquid", "Spray", "Drops", "Injection"])
                    divider

                    navigationLinkRow(title: "Frequency of use", selection: $medicationInfoViewModel.frequency, options: ["Not set", "Occasionally", "Once a day", "Twice a day", "Weekly", "Monthly"])
                }
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.top, 16)

                Spacer()
            }
            .background(Color(.systemGroupedBackground))
            .toolbar(.hidden, for: .navigationBar)

            if medicationInfoViewModel.isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()

                CustomProgressView()
            }
        }
    }
    
    func formRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        HStack {
            content()
        }
        .frame(height: 44)
        .padding(.horizontal, 16)
        .background(Color.white)
    }

    @ViewBuilder
    func textFieldRow(title: String, text: Binding<String>, keyboardType: UIKeyboardType = .default) -> some View {
        formRow {
            Text(title)
                .customFont(style: TypographyStyle.bodyLRegular)
            Spacer()
            TextField("Add \(title)", text: text)
                .customFont(style: TypographyStyle.bodyLRegular)
                .keyboardType(keyboardType)
                .multilineTextAlignment(.trailing)
        }
    }

    @ViewBuilder
    func navigationLinkRow(title: String, selection: Binding<String>, options: [String], placeholder: String? = nil) -> some View {
        NavigationLink {
            SelectionListView(
                selectedValue: selection,
                title: title,
                options: options
            )
        } label: {
            formRow {
                Text(title)
                    .foregroundColor(.primary)
                    .customFont(style: TypographyStyle.bodyLRegular)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text(selection.wrappedValue.isEmpty ? (placeholder ?? "Not set") : selection.wrappedValue)
                        .foregroundColor(.gray)
                        .customFont(style: TypographyStyle.bodyLRegular)
                    
                    if selection.wrappedValue.isEmpty {
                        Image(.arrowRightGray)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private var divider: some View {
        Divider()
            .padding(.leading)
    }
}
