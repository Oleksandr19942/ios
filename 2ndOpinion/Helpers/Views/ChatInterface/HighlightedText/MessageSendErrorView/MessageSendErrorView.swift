//
//  MessageSendErrorView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.10.2025.
//

import SwiftUI

struct MessageSendErrorView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    
    var body: some View {
        if chatViewModel.showHTTPErrorView || chatViewModel.showConnectionFailedView {
            HStack(spacing: 4) {
                Image(.failedToSend)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                
                Text("Failed to send.".localized)
                    .customFont(style: .bodySRegular)
                    .foregroundColor(Color(hex: "#DD2625"))
            }
        }
    }
}

#Preview {
    MessageSendErrorView()
}
