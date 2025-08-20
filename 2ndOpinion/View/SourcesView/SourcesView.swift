//
//  SourcesView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.03.2025.
//

import SwiftUI

struct SourcesView: View {
    @Binding var openSourcesView: Bool
    var openSideBar: (() -> Void)?
    @EnvironmentObject var viewModel: WebsiteViewModel
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Button(action: {
                        openSideBar?()
                        openSourcesView = false
                    }) {
                        Image(.menu)
                            .frame(width: 36, height: 36)
                    }
                    Spacer()
                }
                .padding(.top, 8)
                .padding(.leading, 8)
                .overlay(
                    Text("Sources".localized)
                        .customFont(style: TypographyStyle.buttonL),
                    alignment: .center
                )
                ScrollView {
                    ForEach(Array(viewModel.websites.enumerated()), id: \.element.id) { index, website in
                        VStack(spacing: 0) {
                            NavigationLink(destination: WebView(url: URL(string: website.url)!)) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(website.title)")
                                        .customFont(style: TypographyStyle.bodyLMedium)
                                    Text(website.subtitle)
                                        .customFont(style: TypographyStyle.bodyLRegular)
                                        .foregroundColor(Color(hex: "#999999"))
                                        .lineLimit(2)
                                        .truncationMode(.tail)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    HStack {
                                        AsyncImage(url: URL(string: website.imageURL)) { image in
                                            image
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 20, height: 20)
                                                .cornerRadius(8)
                                        } placeholder: {
                                            Image(systemName: "circle.fill")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 20, height: 20)
                                                .foregroundColor(.gray)
                                                .cornerRadius(8)
                                        }
                                        Text(website.title)
                                            .customFont(style: TypographyStyle.bodyLMedium)
                                    }
                                    .padding(.bottom, 8)
                                }
                                .padding(.horizontal)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            if index < viewModel.websites.count - 1 {
                                Divider()
                                    .frame(height: 1)
                                    .background(Color(.grey242))
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        
                    }
                    Spacer()
                }
            }
        }
    }
}

#Preview {
    SourcesView(openSourcesView: .constant(true))
}
