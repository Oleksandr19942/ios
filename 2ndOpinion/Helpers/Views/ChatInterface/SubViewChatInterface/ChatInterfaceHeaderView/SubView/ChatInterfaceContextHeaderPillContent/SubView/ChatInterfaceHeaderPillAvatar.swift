//
//  ChatInterfaceHeaderPillAvatar.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct ChatInterfaceHeaderPillAvatar: View {
    let avatarImage: UIImage?
    let initials: String

    var body: some View {
        Group {
            if let avatarImage {
                Image(uiImage: avatarImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(Color(.grey))
                        .frame(width: 32, height: 32)

                    Text(initials)
                        .foregroundColor(.grey153)
                        .customFont(style: .bodySRegular)
                }
                .overlay(
                    Circle()
                        .strokeBorder(Color.grey224, lineWidth: 1)
                )
            }
        }
    }
}
