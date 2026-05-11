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

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
    }
}

#Preview {
    FeatureIconView(imageName: "apple_health_logo")
}
