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
            .padding(.trailing)
            .padding(.top, 8)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}
