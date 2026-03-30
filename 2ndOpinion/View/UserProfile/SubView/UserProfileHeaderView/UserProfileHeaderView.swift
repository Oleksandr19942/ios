//
//  UserProfileHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.10.2025.
//

import SwiftUI

struct UserProfileHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationManager
    let onSettingsTap: () -> Void
    let onAccountTap: () -> Void
    private let accountOverlayNamespace: Namespace.ID?
    private let accountOverlayHeroID: String

    init(
        onSettingsTap: @escaping () -> Void = {},
        onAccountTap: @escaping () -> Void = {},
        accountOverlayNamespace: Namespace.ID? = nil,
        accountOverlayHeroID: String = "accountOverlayHero"
    ) {
        self.onSettingsTap = onSettingsTap
        self.onAccountTap = onAccountTap
        self.accountOverlayNamespace = accountOverlayNamespace
        self.accountOverlayHeroID = accountOverlayHeroID
    }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 8)

            HStack {
                Spacer()
                if let accountOverlayNamespace {
                    UniversalCircleButton(action: onAccountTap) {
                        ZStack {
                            UserAvatarView()
                            // Ghost view participates in hero animation, without moving the visible avatar.
                            if !navigationManager.showAccountView {
                                Color.clear
                                    .frame(width: 44, height: 44)
                                    .matchedGeometryEffect(id: accountOverlayHeroID, in: accountOverlayNamespace)
                            }
                        }
                    }
                } else {
                    UniversalCircleButton(action: onAccountTap) {
                        UserAvatarView()
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}

#Preview {
    UserProfileHeaderView()
        .environmentObject(NavigationManager())
}
