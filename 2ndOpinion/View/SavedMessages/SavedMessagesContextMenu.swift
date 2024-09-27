//
//  SavedMessagesContextMenu.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 27.09.2024.
//

import SwiftUI

struct SavedMessagesContextMenu: View {
    var onCopy: () -> Void
    var onRemove: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: onCopy) {
                HStack {
                    Text("Copy")
                    Spacer()
                    Image(.icCopy)
                }
                .padding()
            }
            
            Button(role: .destructive, action: onRemove) {
                HStack {
                    Text("Delete")
                        .foregroundColor(.red)
                    Spacer()
                    Image(.icTrash)
                }
                .padding()
            }
        }
        .cornerRadius(10)
        .shadow(radius: 5)
        .padding()
    }
}
