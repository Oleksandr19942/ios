//
//  StableGraphicalDatePickerCard.swift
//  2ndOpinion
//

import SwiftUI

struct StableGraphicalDatePickerCard: View {
    @Binding var selection: Date
    let range: ClosedRange<Date>

    var body: some View {
        DatePicker(
            "",
            selection: $selection,
            in: range,
            displayedComponents: [.date]
        )
        .datePickerStyle(.wheel)
        .labelsHidden()
        .tint(Constants.AccentsBrand)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 16)
        .animation(nil, value: selection)
    }
}
