//
//  UniversalHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.11.2025.
//

import SwiftUI

struct UniversalHeaderView: View {
    var leftImage: String? = nil
    var rightImage: String? = nil
    var title: String? = nil
    
    var onLeftTap: (() -> Void)? = nil
    var onRightTap: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            if let leftImage = leftImage {
                Button(action: {
                    onLeftTap?()
                }) {
                    Image(leftImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }
            Spacer()
            if let rightImage = rightImage {
                Button(action: {
                    onRightTap?()
                }) {
                    Image(rightImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }
        }
        .overlay {
            if let title = title {
                Text(title)
                    .customFont(style: .bodyLSemiCustom)
            }
        }
        .padding(.horizontal)
        .frame(height: 52)
    }
}
