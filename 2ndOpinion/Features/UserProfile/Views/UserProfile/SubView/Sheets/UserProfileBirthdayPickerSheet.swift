//
//  UserProfileBirthdayPickerSheet.swift
//  2ndOpinion
//

import SwiftUI

struct UserProfileBirthdayPickerSheet: View {
    @ObservedObject var viewModel: UserProfileBirthdayViewModel
    @State private var hasDateChanged = false

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "DateOfBirth".localized) {
                viewModel.isBirthdayPickerVisible = false
            }

            StableGraphicalDatePickerCard(
                selection: $viewModel.selectedBirthdayDate,
                range: viewModel.birthdayDateRange
            )
            .onChange(of: viewModel.selectedBirthdayDate) { _, _ in
                hasDateChanged = true
            }

            sheetFooter(
                action: {
                    Task { await viewModel.saveBirthday() }
                },
                isEnabled: hasDateChanged
            )
        }
        .glassCardStyle(cornerRadius: 32, shadow: .top)
        .onAppear {
            hasDateChanged = false
            viewModel.syncBirthdayPickerSelection()
        }
    }
}
