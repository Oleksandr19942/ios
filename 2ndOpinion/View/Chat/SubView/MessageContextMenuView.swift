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
    var onSave: (ChatDataMessage) -> Void
    
    var body: some View {
        Group {
            Button(action: {
                UIPasteboard.general.string = message.content ?? ""
                onCopy()
            }) {
                HStack {
                    Image("ic_copy")
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("copy".localized)
                        .customFont(style: .bodyLRegular)
                }
            }
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    onSave(message)
                }
            }) {
                HStack {
                    Image("ic_bookmark")
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text(message.isBookmarked ?? false ? "remove".localized : "save".localized)
                        .customFont(style: .bodyLRegular)
                }
            }
        }
    }
}
