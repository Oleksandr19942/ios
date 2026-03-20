//
//  UserProfileHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.10.2025.
//

import SwiftUI

struct UserProfileHeaderView: View {
    let onSettingsTap: () -> Void
    let onAccountTap: () -> Void

    init(
        onSettingsTap: @escaping () -> Void = {},
        onAccountTap: @escaping () -> Void = {}
    ) {
        self.onSettingsTap = onSettingsTap
        self.onAccountTap = onAccountTap
    }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 8)

            HStack {
//            UserProfileCircleButton(action: {}) {
//                Text("Edit")
//                    .lineLimit(1)
//                    .font(.system(size: 14, weight: .semibold))
//            }

                UniversalCircleButton(action: onSettingsTap) {
                    Image(.accountSettings)
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal, 8)
                }

                Spacer()
                UniversalCircleButton(action: onAccountTap) {
                    UserAvatarView()
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}

#Preview {
    UserProfileHeaderView()
}
