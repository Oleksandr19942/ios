//
//  UserAvatarInfoView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.10.2024.
//

import SwiftUI

struct AvatarAnchorBoundsKey: PreferenceKey {
    typealias Value = Anchor<CGRect>?

    static var defaultValue: Value = nil

    static func reduce(value: inout Value, nextValue: () -> Value) {
        if let next = nextValue() {
            value = next
        }
    }
}

struct UserAvatarInfoView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    let isEditMode: Bool
    @Binding var isUploadMenuPresented: Bool
    @Binding var isPhotoPickerPresented: Bool
    @Binding var isCameraPresented: Bool
    @Binding var selectedImage: UIImage?

    @State private var resolvedAvatarImage: UIImage?

    private let avatarSize: CGFloat = 96

    var body: some View {
        VStack() {
            avatarView

            if isEditMode {
                changePhotoButton
            } else {
                Text(userViewModel.user?.displayableName ?? "")
                    .font(.system(size: 28, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .customFont(style: .h2Semi)
                    .padding(.horizontal)

                Text(accountTypeDisplayValue)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Constants.ForegroundForegroundSecondary)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .padding(.horizontal)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
        .animation(.easeInOut(duration: 0.22), value: isEditMode)
        .task(id: userViewModel.user?.avatar) {
            resolvedAvatarImage = await AvatarStorageService.loadImage(
                from: userViewModel.user?.avatar,
                userID: userViewModel.user?.id
            )
        }
        .onChange(of: selectedImage) { newImage in
            guard let newAvatar = newImage else { return }
            resolvedAvatarImage = newAvatar
            Task { await uploadAndSaveAvatar(newAvatar) }
        }
        .onChange(of: userViewModel.user?.avatar) { _, _ in
            guard selectedImage == nil else { return }
            Task {
                resolvedAvatarImage = await AvatarStorageService.loadImage(
                    from: userViewModel.user?.avatar,
                    userID: userViewModel.user?.id
                )
            }
        }
        .sheet(isPresented: $isPhotoPickerPresented) {
            PhotoPicker(selectedImage: $selectedImage)
                .edgesIgnoringSafeArea(.all)
        }
        .sheet(isPresented: $isCameraPresented) {
            ImagePicker(sourceType: .camera) { image in
                selectedImage = image
            }
            .edgesIgnoringSafeArea(.all)
        }
    }

    private var changePhotoButton: some View {
        Button {
            isUploadMenuPresented = true
        } label: {
            HStack(alignment: .center, spacing: 0) {
                Text(resolvedAvatarImage == nil ? "attach_photos".localized : "avatar_change_photo".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
            }
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(Constants.FillsFillsPrimary)
            .cornerRadius(Constants.RadiusRadiusFull)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.RadiusRadiusFull)
                    .inset(by: 0.5)
                    .stroke(Constants.BorderBorderSubtle, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
        .anchorPreference(key: AvatarAnchorBoundsKey.self, value: .bounds) { $0 }
    }

    @ViewBuilder
    private var avatarView: some View {
        Group {
            if let image = resolvedAvatarImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: avatarSize, height: avatarSize)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Image(.rectangle)
                        .resizable()
                        .frame(width: avatarSize, height: avatarSize)

                    Text(userViewModel.user?.initials ?? "")
                        .foregroundColor(.grey153)
                        .customFont(style: .h1Regular)
                }
            }
        }
    }

    private var accountTypeDisplayValue: String {
        switch userViewModel.user?.accountType {
        case .main:
            return "Main profile".localized
        case .child:
            return "Child profile".localized
        case nil:
            return ""
        }
    }

    private func uploadAndSaveAvatar(_ image: UIImage) async {
        guard var user = userViewModel.user, !user.id.isEmpty else { return }
        do {
            let path = try await AvatarStorageService.upload(image, userID: user.id)
            user.avatar = path
            await userViewModel.updateUser(user: user)
        } catch {
            print("Avatar upload failed: \(error)")
        }
    }
}
