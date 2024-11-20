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
    
    var body: some View {
        Group {
            Button(action: {
                UIPasteboard.general.setValue(
                    message.content ?? "",
                    forPasteboardType: UTType.plainText.identifier
                )
            }) {
                Label("Copy", systemImage: "doc.on.doc")
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onBookmarkToggle(message)
                }
            }) {
                Label("Bookmark", systemImage: message.isBookmarked == true ? "bookmark.fill" : "bookmark")
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onLikeToggle(message)
                }
            }) {
                Label("Like", systemImage: "hand.thumbsup")
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onDislikeToggle(message)
                }
            }) {
                Label("Dislike", systemImage: "hand.thumbsdown")
            }
        }
    }
}

