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
    let onEdit: ((Item) -> Void)?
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
            
            if let onEdit = onEdit, !item.contentText.isEmpty {
                Button {
                    onEdit(item)
                } label: {
                    HStack {
                        Image(.editNote)
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("Edit".localized)
                    }
                }
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onRemove(item)
                }
            }) {
                HStack {
                    Image(.icTrashRed)
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("Remove".localized)
                }
            }
        }
    }
}
