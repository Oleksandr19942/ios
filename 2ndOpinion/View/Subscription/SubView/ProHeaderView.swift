//
//  ProHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 21.08.2025.
//


import SwiftUI

struct ProHeaderView: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(.sbProSb)
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
            
            HStack(spacing: 0) {
                Text("2ND Opinion".localized)
                    .customFont(style: TypographyStyle.h1Bold)
                
                Text("Pro".localized)
                    .customFont(style: TypographyStyle.h1Bold)
                    .foregroundColor(Color(hex: "#2B99D2"))
            }
            .multilineTextAlignment(.center)
            
            Text("Go beyond the limits and unlock 2ND Opinion advanced capabilities".localized)
                .multilineTextAlignment(.center)
                .customFont(style: TypographyStyle.bodyXLRegular)
                .foregroundColor(.gray)
                .padding(.bottom, 8)
        }
    }
}
