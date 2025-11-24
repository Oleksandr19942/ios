//
//  SideBarMenuItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct SideBarMenuItemView: View, Equatable {
    let icon: ImageResource
    let title: String
    let navigationTarget: Route
    let closeMenu: (Route) -> Void
    let isSelected: Bool

    static func == (lhs: SideBarMenuItemView, rhs: SideBarMenuItemView) -> Bool {
        return lhs.icon == rhs.icon &&
               lhs.title == rhs.title &&
               lhs.navigationTarget == rhs.navigationTarget &&
               lhs.isSelected == rhs.isSelected
    }

    var body: some View {
        Button(action: {
            closeMenu(navigationTarget)
        }) {
            HStack(spacing: 12) {
                Image(icon)
                Text(title)
                    .customFont(style: .bodyLRegular)
                Spacer()
            }
            .padding(.horizontal, 8)
            .frame(height: 44)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: "F5F5F5") : Color.white)
                    .padding(.trailing, 16)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.vertical, 4)
    }
}

