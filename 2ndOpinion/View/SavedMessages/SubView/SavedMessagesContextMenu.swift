//
//  SavedMessagesContextMenu.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 27.09.2024.
//

import SwiftUI
import UniformTypeIdentifiers

protocol ContextMenuItem {
    var contentText: String { get }
}

extension Note: ContextMenuItem {
    var contentText: String { content ?? "" }
}

extension ChatMessage: ContextMenuItem {
    var contentText: String { content ?? "" }
}

struct SavedMessagesContextMenu<Item: ContextMenuItem>: View {
    let item: Item
    let onCopy: () -> Void
    let onRemove: (Item) -> Void
    
    var body: some View {
        Group {
            Button(action: {
                UIPasteboard.general.setValue(
                    item.contentText,
                    forPasteboardType: UTType.plainText.identifier
                )
                onCopy()
            }) {
                HStack {
                    Image(.icCopy)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("Copy".localized)
                }
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onRemove(item)
                }
            }) {
                HStack {
                    Image(.icBookmark)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("Remove".localized)
                }
            }
        }
    }
}
