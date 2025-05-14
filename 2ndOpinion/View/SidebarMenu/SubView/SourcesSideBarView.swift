//
//  SourcesSideBarView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct SourcesSideBarView: View {
    let closeMenu: (NavigationTo) -> Void
    
    var body: some View {
        Button(action: {
            closeMenu(.sources)
        }) {
            HStack(spacing: 12) {
                Image(.icSources)
                Text("Sources")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            .padding(.trailing)
            .padding(.bottom, 60)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SourcesSideBarView(closeMenu: { _ in })
}
