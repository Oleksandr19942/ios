//
//  UserAvatarInfoView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.10.2024.
//

import SwiftUI

struct UserAvatarInfoView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Binding var selectedImage: UIImage?
    @Binding var isShowingPhotoPicker: Bool
    var onEditTap: () -> Void = {}

    @State private var resolvedAvatarImage: UIImage?

    var body: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                if let image = resolvedAvatarImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 96, height: 96)
                        .clipShape(Circle())
                } else {
                    ZStack {
                        Image(.rectangle)
                            .resizable()
                            .frame(width: 96, height: 96)

                        Text(userViewModel.user?.initials ?? "")
                            .foregroundColor(.grey153)
                            .customFont(style: .h1Regular)
                    }
                }

                Image(.pencil)
                    .resizable()
                    .frame(width: 32, height: 32)
                    .padding(3)
            }
            .onTapGesture {
                isShowingPhotoPicker.toggle()
            }

            Text(userViewModel.user?.displayableName ?? "")
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .customFont(style: .h2Semi)
                .padding(.horizontal)

            Text(userViewModel.user?.email ?? "")
                .foregroundColor(Color.black.opacity(0.56))
                .multilineTextAlignment(.center)
                .font(.system(size: 16, weight: .regular))
                .lineSpacing(4)
                .padding(.horizontal)

//            UniversalWidthCircleButton(
//                action: onEditTap,
//                backgroundColor: Color.black.opacity(0.04)
//            ) {
//                Text("Edit".localized)
//                    .font(.system(size: 16, weight: .semibold))
//            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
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
