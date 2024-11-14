//
//  MessageStatusBarView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 14.11.2024.
//

import SwiftUI

struct MessageStatusBarView: View {
    @Binding var message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isBookmarked == true {
                Text("Saved")
                    .font(.caption)
            }
            
            if let status = message.likeStatus {
                if status != 0 {
                    Image(status == 1 ? "ic_like" : "ic_dislike")
                        .frame(width: 42, height: 36)
                        .background(Color(hex: "EBF5FF"))
                        .cornerRadius(16)
                }
            }
        }
    }
}
