//
//  UserProfileHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.10.2025.
//

import SwiftUI

struct UserProfileHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationService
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
                    UniversalWidthCircleButton(action: onCloseEditTap) {
                        Text("Cancel".localized)
                            .font(.system(size: 16, weight: .medium))
                    }
                } else {
                    UniversalWidthCircleButton {
                        onEditTap()
                    } content: {
                        Text("Edit".localized)
                            .font(.system(size: 16, weight: .medium))
                    }
                }

                Spacer()
                if isEditing {
                    doneButton
                } else {
                    ZStack {
                        UserAvatarView(showsAccountMenu: true)
                        if let accountOverlayNamespace, !navigationManager.showAccountView {
                            Color.clear
                                .frame(width: 44, height: 44)
                                .matchedGeometryEffect(id: accountOverlayHeroID, in: accountOverlayNamespace)
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            .animation(.easeInOut(duration: 0.22), value: isEditing)
            .animation(.easeInOut(duration: 0.22), value: hasProfileChanges)
//            .overlay {
//                if isEditing {
//                    Text("Edit Health Profile".localized)
//                        .font(.system(size: 16, weight: .semibold))
//                        .lineLimit(1)
//                        .allowsHitTesting(false)
//                        .padding(.bottom, 8)
//                }
//            }
        }
    }

    private var doneButton: some View {
        Button(action: onFinishEditTap) {
            HStack(alignment: .center, spacing: 0) {
                Text("Done".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(
                        hasProfileChanges ? .white : Constants.ForegroundForegroundTertiary
                    )
            }
            .padding(10)
            .background(hasProfileChanges ? Color.blue43 : Constants.FillsFillsPrimary)
            .cornerRadius(Constants.RadiusRadiusFull)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.RadiusRadiusFull)
                    .inset(by: 0.5)
                    .stroke(Constants.BorderBorderSubtle, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(!hasProfileChanges)
    }
}

#Preview {
    UserProfileHeaderView()
        .environmentObject(NavigationService())
}
