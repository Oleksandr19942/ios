//
//  AssistantMessageActionBar.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.01.2026.
//

import SwiftUI

struct AssistantMessageActionBar: View {
    var onCopy: () -> Void
    var onSave: () -> Void
    var onShare: () -> Void
    var onLike: () -> Void
    var onDislike: () -> Void
    var isBookmarked: Bool = false
    var likeStatus: Int = 0

    @State private var reaction: AssistantReaction = .none

    var body: some View {
        HStack(spacing: 2) {
            AnimatedActionButton(
                defaultImage: "ic_copy_assistant_bar",
                temporaryImage: "chek_mark_assistant_bar",
                action: onCopy
            )

            AnimatedActionButton(
                defaultImage: isBookmarked ? "ic_save_black_assistant_bar" : "ic_save_assistant_bar",
                temporaryImage: "chek_mark_assistant_bar",
                action: onSave
            )

            AnimatedActionButton(
                defaultImage: "ic_share_assistant_bar",
                temporaryImage: "chek_mark_assistant_bar",
                action: onShare
            )

            if reaction != .dislike {
                LikeDislikeReactionButton(
                    image: likeStatus == 1 ? "ic_like_black_assistant_bar" : "ic_like_assistant_bar"
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        reaction = reaction == .like ? .none : .like
                    }
                    onLike()
                }
            }

            if reaction != .like {
                LikeDislikeReactionButton(
                    image: likeStatus == -1 ? "ic_dislike_black_assistant_bar" : "ic_dislike_assistant_bar"
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        reaction = reaction == .dislike ? .none : .dislike
                    }
                    onDislike()
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: reaction)
        .frame(width: 168, height: 32, alignment: .leading)
        .padding(.leading, 8)
    }
}


#Preview {
    AssistantMessageActionBar {} onSave: {} onShare: {} onLike: {} onDislike: {}
}
