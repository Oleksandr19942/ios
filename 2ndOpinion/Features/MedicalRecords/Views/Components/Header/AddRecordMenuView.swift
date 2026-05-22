//
//  AddRecordMenuView.swift
//  2ndOpinion
//

import SwiftUI

struct AddRecordMenuView: View {
    var closeAndPerform: (@escaping () -> Void) -> Void
    var actionSelectFromGallery: (() -> Void)?
    var actionTakePhoto: (() -> Void)?
    var actionSelectFromFiles: (() -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            menuRow(icon: .icAddPhoto, title: "select_from_gallery".localized, action: actionSelectFromGallery)
            menuRow(icon: .icCamera, title: "take_photo".localized, action: actionTakePhoto)
            menuRow(icon: .openFiles, title: "select_from_files".localized, action: actionSelectFromFiles)
        }
        .frame(width: 238)
        .padding(8)
        .glassCardStyle(cornerRadius: 32, shadow: .top)
    }

    private func menuRow(
        icon: ImageResource,
        title: String,
        action: (() -> Void)?
    ) -> some View {
        Button {
            closeAndPerform { action?() }
        } label: {
            HStack(spacing: 16) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .frame(width: 20, height: 20)

                Text(title)
                    .font(.system(size: 17))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
