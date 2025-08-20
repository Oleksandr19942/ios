//
//  LabeledListSection.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.08.2025.
//

import SwiftUI

struct LabeledListSection: View {
    let title: String
    let items: [String]
    let showsDivider: Bool
    
    var body: some View {
        Group {
            Text(title)
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(items, id: \.self) {
                Text("• \($0)")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            if showsDivider {
                DividerSection()
            }
        }
    }
}
