//
//  GenderPickerSheet.swift
//  2ndOpinion
//

import SwiftUI

struct GenderPickerSheet: View {

    @ObservedObject var viewModel: AccountProfileViewModel
    /// The currently saved gender value (raw string from backend).
    let currentGender: String?
    @State private var selectedGenderRawValue: String?

    init(viewModel: AccountProfileViewModel, currentGender: String?) {
        self.viewModel = viewModel
        self.currentGender = currentGender
        _selectedGenderRawValue = State(initialValue: currentGender)
    }

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "gender".localized) {
                viewModel.isGenderPickerPresented = false
            }

            genderList
                .padding(.horizontal, 16)

            sheetFooter(
                action: {
                    guard let selectedGenderRawValue,
                          let option = viewModel.genderOptions.first(where: { $0.rawValue == selectedGenderRawValue }) else {
                        return
                    }
                    Task {
                        await viewModel.selectGender(option)
                        viewModel.isGenderPickerPresented = false
                    }
                },
                isEnabled: selectedGenderRawValue != nil && selectedGenderRawValue != currentGender
            )
        }
        .background(Color.background)
        .clipShape(RoundedRectangle(cornerRadius: 32))
    }

    private var genderList: some View {
        VStack(spacing: 0) {
            ForEach(Array(viewModel.genderOptions.enumerated()), id: \.element.id) { index, option in
                genderRow(option: option, isSelected: option.rawValue == selectedGenderRawValue)

                if index < viewModel.genderOptions.count - 1 {
                    Divider()
                        .padding(.horizontal, 4)
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func genderRow(
        option: AccountProfileViewModel.GenderOption,
        isSelected: Bool
    ) -> some View {
        Button {
            selectedGenderRawValue = option.rawValue
        } label: {
            HStack(spacing: 8) {
                Text(option.displayName)
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .padding(.leading, 4)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.blue43)
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 52)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
