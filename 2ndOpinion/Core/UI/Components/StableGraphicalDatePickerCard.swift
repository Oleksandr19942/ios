//
//  StableGraphicalDatePickerCard.swift
//  2ndOpinion
//

import SwiftUI

/// Graphical `DatePicker` in a fixed-height white card to avoid sheet layout jumps
/// and first-presentation clipping inside `BottomOverlaySheet`.
struct StableGraphicalDatePickerCard: View {
    @Binding var selection: Date
    let range: ClosedRange<Date>
    var containerHeight: CGFloat = 340

    var body: some View {
        DatePicker(
            "",
            selection: $selection,
            in: range,
            displayedComponents: [.date]
        )
        .datePickerStyle(.graphical)
        .labelsHidden()
        .tint(Constants.AccentsBrand)
        .clipped()
        .frame(maxWidth: .infinity)
        .frame(height: containerHeight, alignment: .top)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 16)
        .animation(nil, value: selection)
    }
}
