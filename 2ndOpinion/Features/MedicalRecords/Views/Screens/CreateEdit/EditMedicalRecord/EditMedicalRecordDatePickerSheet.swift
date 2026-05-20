//
//  EditMedicalRecordDatePickerSheet.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.05.2026.
//

import SwiftUI

struct EditMedicalRecordDatePickerSheet: View {
    @Binding var selectedDate: Date
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "date_of_record".localized, onClose: onDismiss)

            DatePicker(
                "",
                selection: $selectedDate,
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
    }
}

#Preview {
    EditMedicalRecordDatePickerSheet(selectedDate: .constant(Date()), onDismiss: {})
}
