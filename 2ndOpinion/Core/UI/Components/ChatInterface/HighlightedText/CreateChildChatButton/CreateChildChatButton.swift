//
//  CreateChildChatButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.12.2025.
//

import SwiftUI

struct CreateChildChatButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 36)
                .customFont(style: .bodyLMediumTight)
                .background(.blue43)
                .cornerRadius(12)
                .multilineTextAlignment(.center)
        }
        .padding(.leading)
        .padding(.top, 4)
        .padding(.bottom, 8)
    }
}

#Preview {
    CreateChildChatButton(title: "Test", action: {})
}
