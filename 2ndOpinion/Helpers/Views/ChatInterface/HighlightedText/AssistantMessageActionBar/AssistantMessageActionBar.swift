//
//  AssistantMessageActionBar.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.01.2026.
//

import SwiftUI

struct AssistantMessageActionBar: View {
    var showsCopyAction: Bool = true
    var onCopy: () -> Void
    var onSave: () -> Void
    var onShare: () -> Void
    var onLike: () -> Void
    var onDislike: () -> Void
    var isBookmarked: Bool = false
    var likeStatus: Int = 0

    @State private var reactionOverride: AssistantReaction? = nil

    private var reaction: AssistantReaction {
        reactionOverride ?? reactionFromStatus
    }

    private var reactionFromStatus: AssistantReaction {
        if likeStatus == 1 {
            return .like
        }
        if likeStatus == -1 {
            return .dislike
        }
        return .none
    }

    var body: some View {
        HStack(spacing: 8) {
            if showsCopyAction {
                AnimatedActionButton(
                    defaultImage: "ic_copy_assistant_bar",
                    temporaryImage: "chek_mark_assistant_bar",
                    action: onCopy
                )
            }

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
                    image: reaction == .like ? "ic_like_black_assistant_bar" : "ic_like_assistant_bar"
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        reactionOverride = reaction == .like ? .some(.none) : .some(.like)
                    }
                    onLike()
                }
            }

            if reaction != .like {
                LikeDislikeReactionButton(
                    image: reaction == .dislike ? "ic_dislike_black_assistant_bar" : "ic_dislike_assistant_bar"
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        reactionOverride = reaction == .dislike ? .some(.none) : .some(.dislike)
                    }
                    onDislike()
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: reaction)
        .onChange(of: likeStatus) {
            reactionOverride = nil
        }
        .frame(height: 32, alignment: .leading)
        .padding(.leading, 16)
    }
}


#Preview {
    AssistantMessageActionBar {} onSave: {} onShare: {} onLike: {} onDislike: {}
}
