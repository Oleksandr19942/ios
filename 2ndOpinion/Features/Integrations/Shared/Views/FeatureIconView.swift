//
//  FeatureIconView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.07.2025.
//

import SwiftUI

struct FeatureIconView: View {
    let imageName: String
    var width: CGFloat = 342
    var height: CGFloat = 458

    private var imageScale: CGFloat {
        imageName == "apple_health_logo" ? 1.2 : 1
    }

    private var imageYOffset: CGFloat {
        imageName == "apple_health_logo" ? 24 : 0
    }

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFit()
            .scaleEffect(imageScale)
            .offset(y: imageYOffset)
            .frame(width: width, height: height)
            .padding(.top, 32)
    }
}

#Preview {
    FeatureIconView(imageName: "apple_health_logo")
}
