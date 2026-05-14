import SwiftUI

struct ProfileAvatarView: View {
    @ObservedObject var viewModel: AccountProfileViewModel

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                if let image = viewModel.avatarImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 96, height: 96)
                        .clipShape(Circle())
                } else {
                    Text(viewModel.userInitials)
                        .font(.system(size: 40))
                        .foregroundColor(Color.black.opacity(0.32))
                        .frame(width: 96, height: 96)
                        .background(Color.black.opacity(0.04))
                        .clipShape(Circle())
                }

                if viewModel.isUploadingAvatar {
                    Circle()
                        .fill(Color.black.opacity(0.3))
                        .frame(width: 96, height: 96)
                    ProgressView().tint(.white)
                }
            }
            .overlay(Circle().stroke(Color.black.opacity(0.04), lineWidth: 1))

            Button { viewModel.isAvatarMenuPresented = true } label: {
                Text(viewModel.avatarImage != nil ? "avatar_change_photo".localized : "Add photo".localized)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.04))
                    .clipShape(Capsule())
            }
            .overlay(alignment: .top) {
                if viewModel.isAvatarMenuPresented {
                    AvatarPhotoMenuView(
                        hasPhoto: viewModel.avatarImage != nil,
                        onGallery: {
                            viewModel.isAvatarMenuPresented = false
                            viewModel.isPhotoPickerPresented = true
                        },
                        onCamera: {
                            viewModel.isAvatarMenuPresented = false
                            viewModel.isCameraPresented = true
                        },
                        onRemove: {
                            viewModel.isAvatarMenuPresented = false
                            Task { await viewModel.removeAvatar() }
                        }
                    )
                    .frame(width: 228)
                    .offset(y: -8)
                    .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .top)))
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isAvatarMenuPresented)
        .zIndex(1)
    }
}
