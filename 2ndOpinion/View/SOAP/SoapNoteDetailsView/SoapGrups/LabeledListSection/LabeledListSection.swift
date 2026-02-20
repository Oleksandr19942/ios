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
                .padding(.bottom, 8)
                .customFont(style: .bodyLMedium)
            ForEach(items, id: \.self) {
                Text("• \($0)")
                    .padding(.bottom, 8)
                    .customFont(style: .bodyLRegular)
            }
            if showsDivider {
                DividerSection()
                    .padding(.vertical, 8)
            }
        }
    }
}
