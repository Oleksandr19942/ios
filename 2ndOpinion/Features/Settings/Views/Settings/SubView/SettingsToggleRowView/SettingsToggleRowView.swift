//
//  SettingsToggleRowView.swift
//  2ndOpinion
//

import SwiftUI

struct SettingsToggleRowView: View {
    let title: String
    var leadingImage: ImageResource? = nil
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            if let leadingImage {
                Image(leadingImage)
                    .frame(width: 20, height: 20)
                    .padding(.trailing, 8)
            }

            Text(title)
                .customFont(style: .bodyLRegular16_20)
                .lineLimit(1)
                .layoutPriority(1)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
    }
}
