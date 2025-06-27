//
//  InfoHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.06.2025.
//

import SwiftUI

struct InfoHeaderView: View {
    let title: String
    let subtitle: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .customFont(style: TypographyStyle.buttonL)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .foregroundColor(Color(hex: "#999999"))
                    .customFont(style: TypographyStyle.bodyMRegularLH)
            }
        }
        .padding(.top)
        .padding(.horizontal)
    }
}

#Preview {
    InfoHeaderView(title: "Test", subtitle: "Subtitle")
}
