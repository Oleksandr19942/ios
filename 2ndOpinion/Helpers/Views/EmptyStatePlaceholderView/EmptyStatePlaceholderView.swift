//
//  EmptyStatePlaceholderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct EmptyStatePlaceholderView: View {
    let imageName: String
    let title: String
    let subtitle: String
    let buttonTitle: String?
    let onAdd: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 16) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 132, height: 132)
            
            Text(title)
                .customFont(style: .h3Semi)
                .multilineTextAlignment(.center)
                .padding(.bottom, -8)
            
            Text(subtitle)
                .customFont(style: .bodyLRegular)
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding(.horizontal, 16)
            
            if let buttonTitle, let onAdd {
                Button(action: {
                    withAnimation {
                        onAdd()
                    }
                }) {
                    Text(buttonTitle)
                        .customFont(style: .bodyLRegular)
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(Color.blue43)
                        .cornerRadius(20)
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.top)
    }
}
