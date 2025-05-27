//
//  LinksButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import SwiftUI

struct LinksButtonView: View {
    let links: [String?]
    @State private var showLinkSheet: Bool = false

    var body: some View {
        if !links.isEmpty, !links.compactMap({ $0 }).isEmpty {
            Button(action: {
                showLinkSheet = true
            }) {
                HStack(alignment: .center) {
                    Text("\(links.compactMap({ $0 }).count) source\(links.compactMap({ $0 }).count > 1 ? "s" : "")")
                        .foregroundColor(.gray)
                        .customFont(style: TypographyStyle.bodyLRegular)

                    Image(systemName: "link.circle.fill")
                        .foregroundColor(.gray)
                }
                .frame(width: 110, height: 36)
            }
            .sheet(isPresented: $showLinkSheet) {
                LinkListView(links: links.compactMap { $0 })
                    .presentationDetents([.fraction(0.5), .large])
                    .presentationDragIndicator(.visible)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
            )
            .padding(.leading)
        }
    }
}
