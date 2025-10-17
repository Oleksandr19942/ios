//
//  EditChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI

struct EditChatView: View {
    var onRename: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
//            CustomMenuButton(
//                title: "Rename".localized,
//                icon: "renameChat",
//                action: {
//                    onRename?()
//                },
//                foregroundColor: .primary
//            )
//            .frame(height: 44)
//            
//            Rectangle()
//                .fill(Color(.grey242))
//                .frame(height: 1)
            
            
            CustomMenuButton(
                title: "Delete".localized,
                icon: "ic_trash_red",
                action: {
                    onDelete?()
                },
                foregroundColor: .primary
            )
            .frame(height: 44)
        }
        .frame(width: 250)
    }
}

#Preview {
    EditChatView()
}
