//
//  CustomButton.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 04.02.2025.
//

import SwiftUI

struct CustomButton: View {
    let imageName: String
    let text: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                Text(text)
                    .font(.system(size: 14))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(Color.white)
            .cornerRadius(10)
        }
    }
}
