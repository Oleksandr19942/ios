//
//  FormRow.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

struct FormRow: View {
    let title: String
    let isSelected: Bool
    let alwaysShowsIcon: Bool
    let iconName: String
    let onTap: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .customFont(style: TypographyStyle.bodyLRegular)
            Spacer()
            if isSelected || alwaysShowsIcon {
                Image(iconName)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
}
