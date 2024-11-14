//
//  MessageContextMenuView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 14.11.2024.
//

import SwiftUI
import UniformTypeIdentifiers

struct MessageContextMenuView: View {
    @Binding var message: ChatMessage
    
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
                    message.isBookmarked?.toggle()
                }
            }) {
                Label("Bookmark", systemImage: message.isBookmarked == true ? "bookmark.fill" : "bookmark")
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    message.likeStatus = message.likeStatus == 1 ? nil : 1
                }
            }) {
                Label("Like", systemImage: "hand.thumbsup")
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    message.likeStatus = message.likeStatus == -1 ? nil : -1
                }
            }) {
                Label("Dislike", systemImage: "hand.thumbsdown")
            }
        }
    }
}
