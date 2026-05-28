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

            StableGraphicalDatePickerCard(
                selection: $selectedDate,
                range: allowedRange
            )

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
