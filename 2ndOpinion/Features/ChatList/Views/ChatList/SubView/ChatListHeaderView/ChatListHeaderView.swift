//
//  ChatListHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

struct ChatListHeaderView: View {
    var onTrailingButtonTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 8)

            HStack(spacing: 12) {
                Image("2nd")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 32)

                Spacer(minLength: 0)

                UniversalCircleButton(action: onTrailingButtonTap) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.78))
                }
            }
            .padding(.bottom, 10)
            .padding(.horizontal, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
