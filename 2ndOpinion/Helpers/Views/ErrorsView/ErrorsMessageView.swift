//
//  ErrorsMessageView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.10.2025.
//

import SwiftUI

struct ErrorsMessageView: View {
    var retryMessage: (() -> Void)? = nil
    var deleteMessage: (() -> Void)? = nil
    
    
    var body: some View {
        HStack(spacing: 16) {
            Spacer()
            Button(action: {
                retryMessage?()
            }) {
                HStack(spacing: 6) {
                    Image(.retryMessage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                    Text("retry".localized)
                        .customFont(style: .bodyLMediumTight)
                        .foregroundColor(.blue43)
                }
            }
            
            Button(action: {
                deleteMessage?()
            }) {
                HStack(spacing: 6) {
                    Image(.icTrashRed)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                    Text("Delete".localized)
                        .customFont(style: .bodyLMediumTight)
                        .foregroundColor(Color(hex: "#DD2625"))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.clear)
    }
}

#Preview {
    ErrorsMessageView {} deleteMessage: {}
}
