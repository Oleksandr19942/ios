//
//  SavedMessagesMenuItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct SavedMessagesMenuItemView: View {
    let closeMenu: (NavigationTo) -> Void
    
    var body: some View {
        Button(action: {
            closeMenu(.savedMessages)
        }) {
            HStack(spacing: 12) {
                Image(.icBookmarkPr)
                Text("My Notes")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            .padding(.trailing)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SavedMessagesMenuItemView(closeMenu: { _ in })
}
