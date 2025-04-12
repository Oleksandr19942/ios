//
//  SavedMessagesContextMenu.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 27.09.2024.
//

import SwiftUI
import UniformTypeIdentifiers

struct SavedMessagesContextMenu: View {
    var message: ChatMessage
    var onCopy: () -> Void
    var onBookmarkToggle: (ChatMessage) -> Void
    
    var body: some View {
        Group {
            Button(action: {
                UIPasteboard.general.setValue(
                    message.content ?? "",
                    forPasteboardType: UTType.plainText.identifier
                )
                onCopy()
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
                    Text("Remove")
                }
            }
        }
    }
}
