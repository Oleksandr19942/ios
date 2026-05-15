//
//  ChildProfileForm.swift
//  2ndOpinion
//

import SwiftUI

struct ChildProfileForm: View {
    @ObservedObject var viewModel: ChildProfileViewModel

    var body: some View {
        VStack(spacing: 0) {
            nameRow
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

    private var nameRow: some View {
        ProfileChildRow(
            title: "child_first_name".localized,
            text: viewModel.fullName
        )
        .clipShape(RoundedCorner(radius: 22, corners: [.topLeft, .topRight]))
        .onTapGesture { viewModel.showEditName() }
    }

    private var birthdayRow: some View {
        ProfileInfoRow(
            title: "DateOfBirth".localized,
            value: viewModel.birthday ?? "please_specify".localized,
            leadingSystemIcon: "dateProfile",
            action: { viewModel.toggleBirthdayPicker() }
        )
    }

    private var genderRow: some View {
        ProfileInfoRow(
            title: "gender".localized,
            value: viewModel.genderDisplayValue,
            leadingSystemIcon: "sexProfile",
            action: { viewModel.showGenderPicker() }
        )
        .clipShape(RoundedCorner(radius: 22, corners: [.bottomLeft, .bottomRight]))
    }
}
