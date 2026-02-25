//
//  UserProfileHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.10.2025.
//

import SwiftUI

struct UserProfileHeaderView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(.closeProfile)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
            }
            
            Spacer()
        }
        .padding(.horizontal)
        .overlay(
            Text("Account".localized)
                .customFont(style: .bodyLExact)
        )
        .padding(.top, 32)
        .padding(.bottom, 8)
        .background(Color.background)
    }
}

#Preview {
    UserProfileHeaderView()
}
