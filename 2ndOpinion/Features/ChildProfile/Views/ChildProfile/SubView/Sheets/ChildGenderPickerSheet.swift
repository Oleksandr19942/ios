//
//  ChildGenderPickerSheet.swift
//  2ndOpinion
//

import SwiftUI

struct ChildGenderPickerSheet: View {

    @ObservedObject var viewModel: ChildProfileViewModel
    let currentGender: String
    @State private var selectedRawValue: String?

    init(viewModel: ChildProfileViewModel, currentGender: String) {
        self.viewModel = viewModel
        self.currentGender = currentGender
        _selectedRawValue = State(
            initialValue: viewModel.genderOptions
                .first(where: { $0.displayName == currentGender })?.rawValue
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "gender".localized) {
                viewModel.dismissSheet()
            }

            genderList
                .padding(.horizontal, 16)

            sheetFooter(
                action: {
                    guard let selectedRawValue,
                          let option = viewModel.genderOptions.first(where: { $0.rawValue == selectedRawValue })
                    else { return }
                    viewModel.selectGender(option)
                },
                isEnabled: selectedRawValue != nil &&
                    viewModel.genderOptions.first(where: { $0.rawValue == selectedRawValue })?.displayName != currentGender
            )
        }
        .glassCardStyle(cornerRadius: 32, shadow: .top)
    }

    private var genderList: some View {
        VStack(spacing: 0) {
            ForEach(Array(viewModel.genderOptions.enumerated()), id: \.element.id) { index, option in
                genderRow(option: option, isSelected: option.rawValue == selectedRawValue)

                if index < viewModel.genderOptions.count - 1 {
                    Divider()
                        .padding(.horizontal, 16)
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func genderRow(option: ChildProfileViewModel.GenderOption, isSelected: Bool) -> some View {
        Button {
            selectedRawValue = option.rawValue
        } label: {
            HStack(spacing: 8) {
                Text(option.displayName)
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .padding(.leading, 4)

                Spacer()

                if isSelected {
                    Image(.checkMarkTop)
                        .font(.system(size: 16, weight: .medium))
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
