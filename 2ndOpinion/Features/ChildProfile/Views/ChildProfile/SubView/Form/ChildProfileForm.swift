//
//  ChildProfileForm.swift
//  2ndOpinion
//

import SwiftUI

struct ChildProfileForm: View {
    @ObservedObject var viewModel: ChildProfileViewModel
    var focusedField: FocusState<ProfileNameField?>.Binding

    var body: some View {
        VStack(spacing: 0) {
            ProfileNameCard(
                firstName: $viewModel.firstName,
                lastName: $viewModel.lastName,
                focusedField: focusedField,
                usesCardStyle: false,
                maxLength: ProfileNameLimits.childField
            )
            UniversalDivider()
            birthdayRow
            UniversalDivider()
            genderRow
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color(.grey242), lineWidth: 1)
        )
    }

    private var birthdayRow: some View {
        ProfileInfoRow(
            title: "DateOfBirth".localized,
            value: viewModel.birthday ?? "please_specify".localized,
            leadingSystemIcon: "dateProfile",
            action: {
                dismissNameFieldFocus()
                viewModel.toggleBirthdayPicker()
            }
        )
    }

    private var genderRow: some View {
        ProfileInfoRow(
            title: "gender".localized,
            value: viewModel.genderDisplayValue,
            leadingSystemIcon: "sexProfile",
            action: {
                dismissNameFieldFocus()
                viewModel.showGenderPicker()
            }
        )
        .clipShape(RoundedCorner(radius: 22, corners: [.bottomLeft, .bottomRight]))
    }

    private func dismissNameFieldFocus() {
        focusedField.wrappedValue = nil
    }
}
