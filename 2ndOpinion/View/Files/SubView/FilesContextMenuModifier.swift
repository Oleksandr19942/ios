//
//  FilesContextMenuModifier.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.03.2026.
//

import SwiftUI

struct FilesContextMenuModifier: ViewModifier {
    let filePath: String?
    let onDelete: () -> Void

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.contextMenu {
                CustomMenuView(
                    onDelete: onDelete,
                    mode: .deleteOnly
                )
            } preview: {
                FilesContextPreviewView(filePath: filePath)
            }
        } else {
            content.contextMenu {
                CustomMenuView(
                    onDelete: onDelete,
                    mode: .deleteOnly
                )
            }
        }
    }
}

struct FilesContextPreviewView: View {
    let filePath: String?

    var body: some View {
        ZStack {
            if let filePath {
                S3ImageView(
                    fileUrl: filePath,
                    maxWidth: 200,
                    maxHeight: 250,
                    showsBackground: false
                )
            } else {
                Image(.icPdf)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .foregroundStyle(.white)
            }
        }
        .frame(width: 200, height: 250)
    }
}
