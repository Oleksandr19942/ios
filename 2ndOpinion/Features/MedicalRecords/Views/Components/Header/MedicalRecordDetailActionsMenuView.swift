//
//  MedicalRecordDetailActionsMenuView.swift
//  2ndOpinion
//

import SwiftUI

struct MedicalRecordDetailActionsMenuView: View {
    var closeAndPerform: (@escaping () -> Void) -> Void
    var onExploreAI: () -> Void
    var onEdit: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(spacing: 0) {
//            menuRow(
//                icon: "contextMenuChat",
//                title: "Explore with AI".localized,
//                action: onExploreAI
//            )
            menuRow(
                icon: "contextMenuEdit",
                title: "Edit".localized,
                action: onEdit
            )
            menuRow(
                icon: "contextMenuDelete",
                title: "Delete Record".localized,
                action: onDelete,
                isDestructive: true
            )
        }
        .frame(width: 222)
        .padding(8)
        .glassCardStyle(cornerRadius: 32, shadow: .top)
    }

    private func menuRow(
        icon: String,
        title: String,
        action: @escaping () -> Void,
        isDestructive: Bool = false
    ) -> some View {
        Button {
            closeAndPerform(action)
        } label: {
            HStack(spacing: 16) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(isDestructive ? .red : Constants.ForegroundForegroundPrimary)

                Text(title)
                    .font(.system(size: 17))
                    .foregroundColor(isDestructive ? .red : Constants.ForegroundForegroundPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
