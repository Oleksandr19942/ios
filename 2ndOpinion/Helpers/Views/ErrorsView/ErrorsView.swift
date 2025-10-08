//
//  ErrorsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.10.2025.
//

import SwiftUI

struct ErrorsView: View {
    var image: ImageResource
    var title: String
    var subtitle: String
    var showRetryButton: Bool = false
    var retryAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 4) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
            
            Text(title)
                .customFont(style: .bodyLMedium)
            
            Text(subtitle)
                .customFont(style: .bodyLRegular)
                .multilineTextAlignment(.center)
                .foregroundColor(Color.black.opacity(0.56))
            
            if showRetryButton, let retryAction {
                Button(action: retryAction) {
                    Text("Retry".localized)
                        .customFont(style: .bodyLMediumTight)
                        .foregroundColor(.blue43)
                        .clipShape(Capsule())
                }
                .padding(.top, 4)
            }
        }
        .background(Color.clear)
    }
}

#Preview {
    ErrorsView(image: .connectionsFailed, title: "Connection failed", subtitle: "You’re offline. Check your Internet connection.")
    ErrorsView(image: .sendMessageFailed, title: "Message not sent", subtitle: "Please try sending it again.", showRetryButton: true, retryAction: { })
}
