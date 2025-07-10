//
//  DescriptionTextView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct DescriptionTextView: View {
    let text: String
    var body: some View {
        Text(text)
            .customFont(style: TypographyStyle.bodyMRegularLH)
            .foregroundColor(.gray)
            .padding(.top, 4)
            .padding(.horizontal)
    }
}

#Preview {
    DescriptionTextView(text: "Test")
}
