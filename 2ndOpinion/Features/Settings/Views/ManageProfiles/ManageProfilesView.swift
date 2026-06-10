//
//  ManageProfilesView.swift
//  2ndOpinion
//

import SwiftUI

struct ManageProfilesView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var navigationManager: NavigationService
    @EnvironmentObject private var chatViewModel: ChatViewModel
    @EnvironmentObject private var summaryViewModel: SummaryViewModel
    @EnvironmentObject private var subscriptionViewModel: SubscriptionViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var profileToDelete: User?
    @State private var isDeleting = false
    @State private var showSubscriptionSheet = false
    @State private var showCreateChildProfile = false

    private var addChildAction: AddChildAction {
        userViewModel.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
    }

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.top, 24)

                ScrollView {
                    VStack(spacing: 0) {
                        profileList
                            .padding(.top, 16)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .background(Color.background)

            if isDeleting {
                Constants.OverlayOverlayDimmed
                    .ignoresSafeArea()
                CustomProgressView()
            }

            if let user = profileToDelete {
                deleteAlert(for: user)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: profileToDelete?.id)
        .navigationBarHidden(true)
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionView(showSheet: $showSubscriptionSheet)
        }
        .fullScreenCover(isPresented: $showCreateChildProfile) {
            ChildProfile()
        }
        .onChange(of: userViewModel.associatedAccounts.count) { oldCount, newCount in
            if newCount > oldCount && showCreateChildProfile {
                showCreateChildProfile = false
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            UniversalCircleButton(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }

            Spacer()

            Text("ManageProfiles".localized)
                .customFont(style: .bodyLSemiCustom)
                .foregroundColor(.primary)

            Spacer()

            UniversalCircleButton(action: { addProfileTapped() }) {
                Image(.addChild)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
    }

    // MARK: - Profile List

    private var profileList: some View {
        UniversalSectionView(topPadding: 16, horizontalPadding: 0) {
            ForEach(Array(userViewModel.sortedAssociatedAccounts.enumerated()), id: \.element.id) { index, user in
                ManageProfileRowView(
                    user: user,
                    isCurrentUser: user.id == userViewModel.user?.id,
                    showsDivider: index > 0,
                    onDelete: user.accountType == .child ? {
                        withAnimation { profileToDelete = user }
                    } : nil
                )
            }
        }
    }

    // MARK: - Delete Alert

    @ViewBuilder
    private func deleteAlert(for user: User) -> some View {
        ZStack {
            Color.black.opacity(0.2)
                .ignoresSafeArea()

            ProfileDeleteAlertView(
                profileName: user.displayName ?? "\(user.firstName ?? "") \(user.lastName ?? "")".trimmingCharacters(in: .whitespaces),
                onCancel: {
                    withAnimation { profileToDelete = nil }
                },
                onDelete: {
                    let userToDelete = user
                    withAnimation { profileToDelete = nil }
                    confirmDelete(user: userToDelete)
                }
            )
            .padding(.horizontal, 46)
        }
    }

    // MARK: - Actions

    private func addProfileTapped() {
        switch addChildAction {
        case .showChildProfile:
            showCreateChildProfile = true
        case .showSubscriptionSheet:
            showSubscriptionSheet = true
        case .disableButton:
            break
        }
    }

    private func confirmDelete(user: User) {
        isDeleting = true
        Task { @MainActor in
            defer { isDeleting = false }

            let isActivelySwitchedToTarget = userViewModel.user?.id == user.id
            await userViewModel.deleteChildUser(user: user)

            guard userViewModel.errorMessage == nil else { return }

            userViewModel.associatedAccounts.removeAll { $0.id == user.id }

            guard isActivelySwitchedToTarget,
                  let mainAccount = userViewModel.associatedAccounts.first(where: { $0.accountType == .main })
            else { return }

            userViewModel.switchAccount(selectedAccount: mainAccount)
            guard let userID = userViewModel.activeAccount?.id else { return }
            await userViewModel.fetchUserByID(userID)
            chatViewModel.clearChatData()
            chatViewModel.stopListening()
            summaryViewModel.stopListening()
            userViewModel.stopUserSubscription()
            await chatViewModel.fetchChats(userID)
            if let chat = chatViewModel.chat {
                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
            }
        }
    }
}

// MARK: - Delete Confirmation Alert

private struct ProfileDeleteAlertView: View {
    let profileName: String
    let onCancel: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("DeleteProfileAlertTitle".localized(with: profileName))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)

                Text("DeleteProfileAlertBody".localized)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Constants.ForegroundForegroundSecondary)
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
            .padding(.bottom, 16)

            HStack(spacing: 8) {
                Button(action: onCancel) {
                    Text("Cancel".localized)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.ForegroundForegroundPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .background(Capsule().fill(Color.black.opacity(0.04)))
                .buttonStyle(.plain)

                Button(action: onDelete) {
                    Text("YesDeleteButton".localized)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.AccentsRed)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .background(Capsule().fill(Constants.AccentsRed.opacity(0.08)))
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .glassCardStyle(cornerRadius: 40, shadow: .bottom)
    }
}

// MARK: - Profile Row

private struct ManageProfileRowView: View {
    private static let horizontalPadding: CGFloat = 16
    private static let avatarSize: CGFloat = 40
    private static let contentSpacing: CGFloat = 12

    let user: User
    let isCurrentUser: Bool
    var showsDivider: Bool = false
    let onDelete: (() -> Void)?

    @State private var avatarImage: UIImage?

    var body: some View {
        VStack(spacing: 0) {
            if showsDivider {
                HStack(spacing: 0) {
                    Color.clear
                        .frame(width: Self.horizontalPadding + Self.avatarSize + Self.contentSpacing)
                    Rectangle()
                        .fill(Color.black.opacity(0.08))
                        .frame(height: 1)
                }
                .padding(.trailing, Self.horizontalPadding)
            }

            HStack(spacing: Self.contentSpacing) {
                avatarView
                    .frame(width: Self.avatarSize, height: Self.avatarSize)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(Color.black.opacity(0.04), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(displayName)
                        .customFont(style: .bodyLMedium)
                        .foregroundColor(Constants.ForegroundForegroundPrimary)
                        .lineLimit(1)

                    Text(roleLabel)
                        .customFont(style: .bodySRegular)
                        .foregroundColor(Constants.ForegroundForegroundSecondary)
                }

                Spacer()

                if let onDelete {
                    Button(action: onDelete) {
                        Text("Delete".localized)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Constants.AccentsRed)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Constants.AccentsRed.opacity(0.08))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Self.horizontalPadding)
            .padding(.vertical, 12)
        }
        .task(id: user.avatar) {
            avatarImage = await AvatarStorageService.loadImage(from: user.avatar, userID: user.id)
        }
    }

    @ViewBuilder
    private var avatarView: some View {
        if let image = avatarImage {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            ZStack {
                Circle()
                    .fill(Color.black.opacity(0.04))
                Text(user.initials)
                    .foregroundColor(Color(hex: "#a3a3a3"))
                    .customFont(style: .bodyLRegular)
            }
        }
    }

    private var displayName: String {
        let name = user.displayName ?? "\(user.firstName ?? "") \(user.lastName ?? "")".trimmingCharacters(in: .whitespaces)
        return isCurrentUser ? "\(name) \("YouLabel".localized)" : name
    }

    private var roleLabel: String {
        switch user.accountType {
        case .main: return "Main profile".localized
        case .child: return "Child profile".localized
        case nil: return ""
        }
    }
}

#Preview {
    ManageProfilesView()
}
