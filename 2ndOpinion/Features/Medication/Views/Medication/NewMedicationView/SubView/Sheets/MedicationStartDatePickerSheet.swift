//
//  MedicationStartDatePickerSheet.swift
//  2ndOpinion
//

import SwiftUI

struct MedicationStartDatePickerSheet: View {
    @ObservedObject var viewModel: MedicationInfoViewModel
    @State private var hasDateChanged = false

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "Start Date".localized) {
                viewModel.dismissStartDatePicker()
            }

            StableGraphicalDatePickerCard(
                selection: $viewModel.selectedStartDate,
                range: viewModel.startDateRange
            )
            .onChange(of: viewModel.selectedStartDate) { _, _ in
                hasDateChanged = true
            }

            sheetFooter(
                action: { viewModel.saveStartDate() },
                isEnabled: hasDateChanged
            )
        }
        .glassCardStyle(cornerRadius: 32, shadow: .top)
        .onAppear {
            hasDateChanged = false
        }
    }
}
