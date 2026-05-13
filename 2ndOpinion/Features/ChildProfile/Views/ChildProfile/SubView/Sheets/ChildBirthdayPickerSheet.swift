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

            DatePicker(
                "",
                selection: $viewModel.selectedBirthdayDate,
                in: viewModel.birthdayDateRange,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
            .labelsHidden()
            .padding(.vertical, 8)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 16)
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
