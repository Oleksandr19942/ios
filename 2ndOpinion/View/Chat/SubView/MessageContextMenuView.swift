//
//  MessageContextMenuView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 14.11.2024.
//

import SwiftUI
import UniformTypeIdentifiers

struct MessageContextMenuView: View {
    var message: ChatMessage
    var onBookmarkToggle: (ChatMessage) -> Void
    var onLikeToggle: (ChatMessage) -> Void
    var onDislikeToggle: (ChatMessage) -> Void
    var showLikeDislikeButtons: Bool
    
    var body: some View {
        Group {
            Button(action: {
                UIPasteboard.general.setValue(
                    message.content ?? "",
                    forPasteboardType: UTType.plainText.identifier
                )
            }) {
                HStack {
                    Image("copy")
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("Copy")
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
                    Text("Save")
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
                        Text("Like")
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
                        Text("Dislike")
                    }
                }
            }
            
            ShareLink(item: URL(string: "https://www.2ndopinions.ai")!, subject: Text("Check this from 2ND Opinion"), message: Text(message.content ?? ""))
        }
    }
}
