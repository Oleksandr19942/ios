//
//  ChildBirthdayPickerSheet.swift
//  2ndOpinion
//

import SwiftUI

struct ChildBirthdayPickerSheet: View {
    @ObservedObject var viewModel: ChildProfileViewModel
    @State private var hasDateChanged = false

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "DateOfBirth".localized) {
                viewModel.dismissSheet()
            }

            StableGraphicalDatePickerCard(
                selection: $viewModel.selectedBirthdayDate,
                range: viewModel.birthdayDateRange
            )
            .onChange(of: viewModel.selectedBirthdayDate) { _, _ in
                hasDateChanged = true
            }

            sheetFooter(
                action: { viewModel.saveBirthday() },
                isEnabled: hasDateChanged
            )
        }
        .glassCardStyle(cornerRadius: 32, shadow: .top)
        .onAppear {
            hasDateChanged = false
        }
    }
}
