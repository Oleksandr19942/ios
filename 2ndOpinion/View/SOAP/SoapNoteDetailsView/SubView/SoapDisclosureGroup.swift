//
//  SoapDisclosureGroup.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapDisclosureGroup<Content: View>: View {
    let title: String
    @Binding var isExpanded: Bool
    let content: Content
    
    init(title: String, isExpanded: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.title = title
        self._isExpanded = isExpanded
        self.content = content()
    }
    
    var body: some View {
        DisclosureGroup(
            isExpanded: $isExpanded,
            content: {
                VStack(alignment: .leading, spacing: 6) {
                    content
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .foregroundColor(.black)
                .padding(.top, 6)
            },
            label: {
                Text(title)
                    .foregroundColor(.black)
                    .customFont(style: TypographyStyle.bodyLSemibold)
                    .padding(.leading, 6)
            }
        )
        .padding(.leading, 12)
        .padding(.trailing)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .tint(.gray)
    }
}
