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
            .customFont(style: .bodyMRegular)
            .foregroundColor(Color.black.opacity(0.56))
            .padding(.horizontal)
            .padding(.bottom, 24)
    }
}

#Preview {
    DisclaimerText()
}
