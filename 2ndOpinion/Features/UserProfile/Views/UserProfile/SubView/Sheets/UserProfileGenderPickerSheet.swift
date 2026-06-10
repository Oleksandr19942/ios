//
//  UserProfileGenderPickerSheet.swift
//  2ndOpinion
//

import SwiftUI

struct UserProfileGenderPickerSheet: View {

    @ObservedObject var viewModel: UserProfileGenderViewModel
    let currentGenderRawValue: String?
    @State private var selectedGenderRawValue: String?

    init(viewModel: UserProfileGenderViewModel, currentGenderRawValue: String?) {
        self.viewModel = viewModel
        let normalized = viewModel.resolveGenderRawValue(from: currentGenderRawValue)
        self.currentGenderRawValue = normalized
        _selectedGenderRawValue = State(initialValue: normalized)
    }

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "Gender".localized) {
                viewModel.isGenderPickerVisible = false
            }

            genderList
                .padding(.horizontal, 16)

            sheetFooter(
                action: {
                    guard let selectedGenderRawValue,
                          let option = viewModel.genderOptions.first(where: { $0.rawValue == selectedGenderRawValue })
                    else { return }

                    Task {
                        await viewModel.selectGender(option)
                    }
                },
                isEnabled: {
                    guard let selectedGenderRawValue else { return false }
                    guard let currentGenderRawValue else { return true }
                    return selectedGenderRawValue.caseInsensitiveCompare(currentGenderRawValue) != .orderedSame
                }()
            )
        }
        .glassCardStyle(cornerRadius: 32, shadow: .top)
        .onAppear {
            selectedGenderRawValue = viewModel.normalizedCurrentGenderRawValue
        }
    }

    private var genderList: some View {
        VStack(spacing: 0) {
            ForEach(Array(viewModel.genderOptions.enumerated()), id: \.element.id) { index, option in
                genderRow(
                    option: option,
                    isSelected: viewModel.isOptionSelected(option, selectedRawValue: selectedGenderRawValue)
                )

                if index < viewModel.genderOptions.count - 1 {
                    Divider()
                        .padding(.horizontal, 16)
                }
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func genderRow(
        option: UserProfileGenderViewModel.GenderOption,
        isSelected: Bool
    ) -> some View {
        Button {
            selectedGenderRawValue = option.rawValue
        } label: {
            HStack(spacing: 8) {
                Text(option.displayName)
                    .font(.system(size: 16))
                    .foregroundStyle(.primary)
                    .padding(.leading, 4)

                Spacer()

                Image(.checkMarkTop)
                    .font(.system(size: 16, weight: .medium))
                    .frame(width: 20, height: 20)
                    .opacity(isSelected ? 1 : 0)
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
