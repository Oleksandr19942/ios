//
//  SideBarMenuItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct SideBarMenuItemView: View {
    let icon: ImageResource
    let title: String
    let navigationTarget: NavigationTo
    let closeMenu: (NavigationTo) -> Void
    let isSelected: Bool

    var body: some View {
        Button(action: {
            closeMenu(navigationTarget)
        }) {
            HStack(spacing: 12) {
                Image(icon)
                Text(title)
                    .customFont(style: TypographyStyle.bodyLRegular)
                Spacer()
            }
            .padding(.horizontal, 8)
            .frame(height: 44)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: "F5F5F5") : Color.white)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}
