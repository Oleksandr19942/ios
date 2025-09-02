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
                .customFont(style: TypographyStyle.h3Semi)
                .multilineTextAlignment(.center)
            
            Text(subtitle)
                .customFont(style: TypographyStyle.bodyLRegular)
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding(.horizontal)
            
            if let buttonTitle, let onAdd {
                Button(buttonTitle) {
                    withAnimation {
                        onAdd()
                    }
                }
                .customFont(style: TypographyStyle.bodyLRegular)
                .padding(.horizontal, 8)
                .frame(height: 44)
                .background(Color.blue43)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.top)
    }
}
