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

    var body: some View {
        if !links.isEmpty, !links.compactMap({ $0 }).isEmpty {
            Button(action: {
                showLinkSheet = true
            }) {
                HStack(alignment: .center, spacing: 8) {
                    Text("\(links.compactMap({ $0 }).count) source\(links.compactMap({ $0 }).count > 1 ? "s" : "")")
                        .foregroundColor(Color.black.opacity(0.6))
                        .customFont(style: TypographyStyle.bodyLRegular)
                    ZStack {
//                        if linkListViewModel.linkMetadata.allSatisfy({ $0.imageUrl == nil }) {
//                            Image(systemName: "link.circle.fill")
//                                .foregroundColor(Color.black.opacity(0.6))
//                        }

                        ForEach(linkListViewModel.linkMetadata.indices, id: \.self) { index in
                            if let imageUrl = linkListViewModel.linkMetadata[index].imageUrl,
                               let imageUrlObj = URL(string: imageUrl) {
                                AsyncImage(url: imageUrlObj) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 20, height: 20)
                                        .cornerRadius(8)
                                        .offset(x: CGFloat(index * 5))
                                        .zIndex(Double(-index))
                                } placeholder: {
                                    Color.gray.opacity(0.2)
                                        .frame(width: 20, height: 20)
                                        .cornerRadius(8)
                                        .offset(x: CGFloat(index * 5))
                                        .zIndex(Double(-index))
                                }
                            }
                        }
                    }
                    Spacer()
                }
                .frame(width: calculatedWidth, height: 36)
                .padding(.horizontal, 8)
                .onAppear {
                    linkListViewModel.setLinks(links.compactMap { $0 })
                }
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

    private var calculatedWidth: CGFloat {
        let baseWidth: CGFloat = 90
        let imageWidth: CGFloat = 20
        let offsetPerImage: CGFloat = 10
        let imageCount = linkListViewModel.linkMetadata.filter { $0.imageUrl != nil }.count
        if imageCount == 0 {
            return baseWidth
        }
        let additionalWidth = imageWidth + CGFloat(imageCount - 1) * offsetPerImage
        return baseWidth + additionalWidth
    }
}

#Preview {
    LinksButtonView(links: ["", "", ""])
}
