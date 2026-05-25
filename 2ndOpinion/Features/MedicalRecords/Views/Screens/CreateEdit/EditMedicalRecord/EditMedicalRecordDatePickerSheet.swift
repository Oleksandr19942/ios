//
//  EditMedicalRecordDatePickerSheet.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.05.2026.
//

import SwiftUI

struct EditMedicalRecordDatePickerSheet: View {
    @Binding var selectedDate: Date
    let allowedRange: ClosedRange<Date>
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "date_of_record".localized, onClose: onDismiss)

            DatePicker(
                "",
                selection: $selectedDate,
                in: allowedRange,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
            .labelsHidden()
            .tint(Constants.AccentsBrand)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 16)

            sheetFooter(action: onDismiss)
        }
        .glassCardStyle(cornerRadius: 32, shadow: .top)
        .onAppear(perform: clampSelectionIfNeeded)
    }

    private func clampSelectionIfNeeded() {
        let clampedDate = MedicalRecordRecordDateRange.clamp(selectedDate, to: allowedRange)
        guard clampedDate != selectedDate else { return }
        selectedDate = clampedDate
    }
}

#Preview {
    let today = Calendar.current.startOfDay(for: Date())
    let lowerBound = Calendar.current.date(byAdding: .year, value: -30, to: today) ?? today

    return EditMedicalRecordDatePickerSheet(
        selectedDate: .constant(today),
        allowedRange: lowerBound...today,
        onDismiss: {}
    )
}
