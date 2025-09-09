//
//  MessageContextMenuView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 14.11.2024.
//

import SwiftUI
import UniformTypeIdentifiers

struct MessageContextMenuView: View {
    var message: ChatDataMessage
    var onCopy: () -> Void
    var onBookmarkToggle: (ChatDataMessage) -> Void
    var onLikeToggle: (ChatDataMessage) -> Void
    var onDislikeToggle: (ChatDataMessage) -> Void
    var showLikeDislikeButtons: Bool
    var onSelectMessage: () -> Void
    
    var body: some View {
        Group {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onSelectMessage()
                }
            }) {
                HStack {
                    Image(.selectMessages)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("select".localized)
                        .customFont(style: TypographyStyle.bodyLRegular)
                }
            }
            
            Button(action: {
                UIPasteboard.general.string = message.content ?? ""
                onCopy()
            }) {
                HStack {
                    Image("ic_copy")
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("copy".localized)
                        .customFont(style: TypographyStyle.bodyLRegular)
                }
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onBookmarkToggle(message)
                }
            }) {
                HStack {
                    Image("ic_bookmark")
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text(message.isBookmarked ?? false ? "remove".localized : "save".localized)
                        .customFont(style: TypographyStyle.bodyLRegular)
                }
            }
            if showLikeDislikeButtons {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        onLikeToggle(message)
                    }
                }) {
                    HStack {
                        Image(message.likeStatus == 1 ? "ic_liked" : "ic_like")
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("good_response".localized)
                            .customFont(style: TypographyStyle.bodyLRegular)
                    }
                }
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        onDislikeToggle(message)
                    }
                }) {
                    HStack {
                        Image(message.likeStatus == -1 ? "ic_disliked" : "ic_dislike")
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("bad_response".localized)
                            .customFont(style: TypographyStyle.bodyLRegular)
                    }
                }
            }
        }
    }
}
