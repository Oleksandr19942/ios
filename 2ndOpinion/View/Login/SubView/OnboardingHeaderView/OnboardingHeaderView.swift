//
//  OnboardingHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.11.2025.
//


import SwiftUI

struct OnboardingHeaderView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image("smallLogo")
                .frame(width: 80, height: 40)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top)

            GifImageView("2nd")
                .frame(width: 328, height: 320)
                .scaleEffect(0.8)
                .scaledToFit()

            Text("onboarding_title".localized)
                .customFont(style: TypographyStyle.h3Bold)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)

            Text("onboarding_subtitle".localized)
                .foregroundColor(Color.black.opacity(0.56))
                .customFont(style: TypographyStyle.bodyLRegular)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)
        }
    }
}