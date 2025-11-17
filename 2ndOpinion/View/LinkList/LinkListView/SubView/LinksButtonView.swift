//
//  LinksButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import SwiftUI

struct LinksButtonView: View {
    @EnvironmentObject private var linkListViewModel: LinkListViewModel
    let links: [String?]
    let messageId: String
    @State private var showLinkSheet: Bool = false
    private let overlapSpacing: CGFloat = -12
    
    var body: some View {
        let validLinks = Array(Set(links.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }))
        if !validLinks.isEmpty {
            Button(action: {
                showLinkSheet = true
            }) {
                HStack(alignment: .center, spacing: 8) {
                    Text("\(validLinks.count) source\(validLinks.count > 1 ? "s" : "")")
                        .foregroundColor(Color.black.opacity(0.6))
                        .customFont(style: TypographyStyle.bodyLRegular)
                    
                    HStack(spacing: overlapSpacing) {
                        ForEach(linkListViewModel.linksByMessage[messageId] ?? [], id: \.id) { link in
                            if let imageUrl = link.imageUrl, let imageUrlObj = URL(string: imageUrl) {
                                AsyncImage(url: imageUrlObj) { phase in
                                    switch phase {
                                    case .empty:
                                        Image("sources_pl")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                            .cornerRadius(8)
                                        
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 20, height: 20)
                                            .cornerRadius(8)
                                            .clipped()
                                        
                                    case .failure(_):
                                        Image("sources_pl")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                            .cornerRadius(8)
                                        
                                    @unknown default:
                                        Image("sources_pl")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                            .cornerRadius(8)
                                    }
                                }
                            } else {
                                Image("sources_pl")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                .frame(height: 36)
                .padding(.horizontal, 16)
                .contentShape(Rectangle())
                .onAppear {
                    linkListViewModel.setLinks(validLinks, for: messageId)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
                )
            }
            .sheet(isPresented: $showLinkSheet) {
                LinkListView(links: validLinks, messageId: messageId)
                    .presentationDetents([.fraction(0.5), .large])
                    .presentationDragIndicator(.visible)
            }
            .padding(.leading, 8)
        }
    }
}

#Preview {
    LinksButtonView(links: ["", "", ""], messageId: "")
}
