//
//  LinksButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import SwiftUI

struct LinksButtonView: View {
    @StateObject private var linkListViewModel = LinkListViewModel() 
    let links: [String?]
    @State private var showLinkSheet: Bool = false
    private let overlapSpacing: CGFloat = -12

    var body: some View {
        if !links.isEmpty, !links.compactMap({ $0 }).isEmpty {
            Button(action: {
                showLinkSheet = true
            }) {
                HStack(alignment: .center, spacing: 8) {
                    Text("\(links.compactMap({ $0 }).count) source\(links.compactMap({ $0 }).count > 1 ? "s" : "")")
                        .foregroundColor(Color.black.opacity(0.6))
                        .customFont(style: TypographyStyle.bodyLRegular)
                    
                    HStack(spacing: overlapSpacing) {
                        ForEach(linkListViewModel.linkMetadata.indices, id: \.self) { index in
                            if let imageUrl = linkListViewModel.linkMetadata[index].imageUrl,
                               let imageUrlObj = URL(string: imageUrl) {
                                AsyncImage(url: imageUrlObj) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 20, height: 20)
                                        .cornerRadius(8)
                                        .clipped()
                                } placeholder: {
                                    Color.gray.opacity(0.2)
                                        .frame(width: 20, height: 20)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                }
                .frame(height: 36)
                .padding(.horizontal, 8)
                .onAppear {
                    linkListViewModel.setLinks(links.compactMap { $0 })
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
                )
            }
            .sheet(isPresented: $showLinkSheet) {
                LinkListView(links: links.compactMap { $0 })
                    .presentationDetents([.fraction(0.5), .large])
                    .presentationDragIndicator(.visible)
            }
            .padding(.leading)
        }
    }
}

#Preview {
    LinksButtonView(links: ["", "", ""])
}
