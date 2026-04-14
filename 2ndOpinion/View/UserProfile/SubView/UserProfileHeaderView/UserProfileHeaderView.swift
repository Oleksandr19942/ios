//
//  UserProfileHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.10.2025.
//

import SwiftUI

struct UserProfileHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationManager
    let isEditing: Bool
    let hasProfileChanges: Bool
    let onEditTap: () -> Void
    let onCloseEditTap: () -> Void
    let onFinishEditTap: () -> Void
    let onSettingsTap: () -> Void
    let onAccountTap: () -> Void
    private let accountOverlayNamespace: Namespace.ID?
    private let accountOverlayHeroID: String

    init(
        isEditing: Bool = false,
        hasProfileChanges: Bool = false,
        onEditTap: @escaping () -> Void = {},
        onCloseEditTap: @escaping () -> Void = {},
        onFinishEditTap: @escaping () -> Void = {},
        onSettingsTap: @escaping () -> Void = {},
        onAccountTap: @escaping () -> Void = {},
        accountOverlayNamespace: Namespace.ID? = nil,
        accountOverlayHeroID: String = "accountOverlayHero"
    ) {
        self.isEditing = isEditing
        self.hasProfileChanges = hasProfileChanges
        self.onEditTap = onEditTap
        self.onCloseEditTap = onCloseEditTap
        self.onFinishEditTap = onFinishEditTap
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
                if isEditing {
                    UniversalCircleButton {
                        onCloseEditTap()
                    } content: {
                        Image(.closeAccount)
                            .font(.system(size: 16, weight: .semibold))
                    }
                } else {
                    UniversalWidthCircleButton {
                        onEditTap()
                    } content: {
                        Text("Edit".localized)
                            .customFont(style: .bodyLRegular)
                    }
                }

                Spacer()
                if isEditing {
                    UniversalCircleButtonWhite(
                        action: { onFinishEditTap() },
                        size: 44,
                        backgroundColor: .blue43
                    ) {
                        Image(.updateNote)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .opacity(hasProfileChanges ? 1 : 0.56)
                    .disabled(!hasProfileChanges)
                } else {
                    if let accountOverlayNamespace {
                        UniversalCircleButton(action: onAccountTap) {
                            ZStack {
                                UserAvatarView()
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
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            .animation(.easeInOut(duration: 0.22), value: isEditing)
            .animation(.easeInOut(duration: 0.22), value: hasProfileChanges)
            .overlay {
                if isEditing {
                    Text("Edit Health Profile".localized)
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(1)
                        .allowsHitTesting(false)
                        .padding(.bottom, 8)
                }
            }
        }
    }
}

#Preview {
    UserProfileHeaderView()
        .environmentObject(NavigationManager())
}
