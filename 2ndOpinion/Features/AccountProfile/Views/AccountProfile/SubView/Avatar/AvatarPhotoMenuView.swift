import SwiftUI

struct AvatarPhotoMenuView: View {
    let hasPhoto: Bool
    let onGallery: () -> Void
    let onCamera: () -> Void
    let onRemove: () -> Void

    private let destructiveColor = Color(red: 1.0, green: 56 / 255, blue: 60 / 255)

    var body: some View {
        VStack(spacing: 24) {
            menuItem(
                icon: .icAddPhoto,
                title: "avatar_choose_from_gallery".localized,
                action: onGallery
            )
            menuItem(
                icon: .icCamera,
                title: "take_photo".localized,
                action: onCamera
            )
            if hasPhoto {
                menuItem(
                    icon: .icTrashRed,
                    title: "avatar_remove_photo".localized,
                    action: onRemove,
                    isDestructive: true
                )
            }
        }
        .padding(.vertical, 16)
        .glassCardStyle(cornerRadius: 32, shadow: .bottom)
    }

    private func menuItem(
        icon: ImageResource,
        title: String,
        action: @escaping () -> Void,
        isDestructive: Bool = false
    ) -> some View {
        let tint: Color = isDestructive ? destructiveColor : Constants.ForegroundForegroundPrimary
        return Button(action: action) {
            HStack(spacing: 16) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(tint)
                    .frame(width: 20, height: 20)

                Text(title)
                    .font(.system(size: 17))
                    .foregroundColor(tint)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
