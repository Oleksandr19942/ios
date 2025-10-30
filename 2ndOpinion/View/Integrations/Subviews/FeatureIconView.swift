//
//  FeatureIconView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.07.2025.
//

import SwiftUI

struct FeatureIconView: View {
    let imageName: String
    var size: CGFloat = 72
    
    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }
}

#Preview {
    FeatureIconView(imageName: "apple_health_logo")
}

