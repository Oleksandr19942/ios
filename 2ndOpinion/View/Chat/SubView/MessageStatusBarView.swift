//
//  MessageStatusBarView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 14.11.2024.
//

import SwiftUI

struct MessageStatusBarView: View {
    var message: ChatDataMessage
    var showSavedText: Bool

    var body: some View {
        HStack {
            if showSavedText && message.isBookmarked == true {
                Text("Saved".localized)
                    .font(.caption)
            }
            
            if let status = message.likeStatus {
                if status != 0 {
                    Image(status == 1 ? "ic_liked" : "ic_disliked")
                        .frame(width: 42, height: 36)
                        .background(Color(hex: "EBF5FF"))
                        .cornerRadius(16)
                }
            }
        }
        .padding(.leading, 12)
    }
}
