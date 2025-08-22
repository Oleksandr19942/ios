//
//  SecondOpinionLogoView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.07.2025.
//

import SwiftUI

struct SecondOpinionLogoView: View {
    let isCompactHeight = UIScreen.main.bounds.height < 700
    var body: some View {
        Image(._2Nd)
            .resizable()
            .scaledToFit()
            .frame(width: 60, height: 24)
            .padding(.top, isCompactHeight ? 36.5 : 80)
            .padding(.leading, 8)
    }
}

#Preview {
    SecondOpinionLogoView()
}
