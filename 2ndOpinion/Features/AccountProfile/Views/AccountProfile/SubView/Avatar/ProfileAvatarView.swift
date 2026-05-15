import SwiftUI

struct AvatarMenuButtonBoundsKey: PreferenceKey {
    static var defaultValue: Anchor<CGRect>?

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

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
            .anchorPreference(key: AvatarMenuButtonBoundsKey.self, value: .bounds) { $0 }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isAvatarMenuPresented)
    }
}
