//
//  MessageContextMenu.swift
//  2ndOpinion
//
//  Created by Nikandr on 19.07.2024.
//

import SwiftUI

struct MessageContextMenu: View {
    var onCopy: () -> Void
    var onSave: () -> Void
    var onLike: () -> Void
    var onDislike: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button(action: onLike) {
                    Text("Like")
                    Image(.icLike)
                        .padding()
                }
                Button(action: onDislike) {
                    Text("Dislike")
                    Image(.icDislike)
                        .padding()
                }
            }
            .padding(.horizontal)

            Button(action: onCopy) {
                HStack {
                    Text("Copy")
                    Spacer()
                    Image(.icCopy)
                }
                .padding()
            }

            Button(action: onSave) {
                HStack {
                    Text("Save")
                    Spacer()
                    Image(.icBookmark)
                }
                .padding()
            }
        }
        .cornerRadius(10)
        .shadow(radius: 5)
        .padding()
    }
}
