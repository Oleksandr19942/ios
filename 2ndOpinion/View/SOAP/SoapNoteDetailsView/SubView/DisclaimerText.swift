//
//  DisclaimerText.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct DisclaimerText: View {
    var body: some View {
        Text("2ND Opinion is an AI assistant, not a licensed doctor, does not practice medicine, and does not provide medical advice or care. Always discuss 2ND Opinion output with a doctor.")
            .customFont(style: TypographyStyle.bodyMRegular)
            .foregroundColor(Color(hex: "#0A0A0A"))
    }
}

#Preview {
    DisclaimerText()
}
