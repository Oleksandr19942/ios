//
//  DisclaimerText.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct DisclaimerText: View {
    var body: some View {
        Text("DisclaimerText".localized)
            .customFont(style: TypographyStyle.bodyMRegular)
            .foregroundColor(Color(hex: "#0A0A0A"))
    }
}

#Preview {
    DisclaimerText()
}
