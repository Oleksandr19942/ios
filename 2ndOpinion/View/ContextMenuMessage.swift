//
//  ContextMenuMessage.swift
//  2ndOpinion
//
//  Created by Nikandr on 19.07.2024.
//

import SwiftUI

struct ContextMenuMessage: View {
    var onCopy: () -> Void
    var onSave: () -> Void
    var onLike: () -> Void
    var onDislike: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button(action: onLike) {
                    Text("Like")
                    Image("like")
                        .padding()
                }
                Button(action: onDislike) {
                    Text("Dislike")
                    Image("dislike")
                        .padding()
                }
            }
            .padding(.horizontal)

            Button(action: onCopy) {
                HStack {
                    Text("Copy")
                    Spacer()
                    Image("copy")
                }
                .padding()
            }

            Button(action: onSave) {
                HStack {
                    Text("Save")
                    Spacer()
                    Image("bookmark")
                }
                .padding()
            }
        }
        .cornerRadius(10)
        .shadow(radius: 5)
        .padding()
    }
}
