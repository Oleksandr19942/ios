//
//  LinkListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import SwiftUI

struct LinkListView: View {
    @StateObject private var linkListViewModel = LinkListViewModel()
    let links: [String]
    
    var body: some View {
        NavigationView {
            ScrollView {
                ForEach(linkListViewModel.linkMetadata.indices, id: \.self) { index in
                    let metadata = linkListViewModel.linkMetadata[index]
                    if let url = URL(string: metadata.url) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("\(index + 1).")
                                    .foregroundColor(.black)
                                    .lineLimit(1)
                                    .customFont(style: TypographyStyle.bodyLMedium)
                                
                                Text(metadata.title)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                    .foregroundColor(.black)
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                Spacer()
                            }
                            
                            Text(metadata.description)
                                .foregroundColor(Color(hex: "#999999"))
                                .customFont(style: TypographyStyle.bodySRegular)
                                .lineLimit(2)
                            
                            if let imageUrl = metadata.imageUrl, let imageUrlObj = URL(string: imageUrl) {
                                AsyncImage(url: imageUrlObj) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 20, height: 20)
                                        .cornerRadius(8)
                                } placeholder: {
                                    Color.gray.opacity(0.2)
                                        .frame(width: 20, height: 20)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .frame(height: 80)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            UIApplication.shared.open(url)
                        }
                    }
                    
                    if index < linkListViewModel.linkMetadata.count - 1 {
                        Divider()
                            .frame(height: 1)
                            .background(Color(hex: "#F2F2F2"))
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Sources")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                linkListViewModel.setLinks(links)
            }
        }
    }
}

#Preview {
    LinkListView(links: ["", "", "","", "", "", ""])
}

// WEBView LinkListView

//struct LinkListView: View {
//    @StateObject private var linkListViewModel = LinkListViewModel()
//    let links: [String]
//    
//    var body: some View {
//        NavigationView {
//            ScrollView {
//                ForEach(linkListViewModel.linkMetadata.indices, id: \.self) { index in
//                    let metadata = linkListViewModel.linkMetadata[index]
//                    if let url = URL(string: metadata.url) {
//                        NavigationLink(destination: WebView(url: url)) {
//                            VStack(alignment: .leading, spacing: 8) {
//                                HStack {
//                                    Text("\(index + 1).")
//                                        .foregroundColor(.black)
//                                        .lineLimit(1)
//                                        .customFont(style: TypographyStyle.bodyLMedium)
//                                    
//                                    Text(metadata.title)
//                                        .customFont(style: TypographyStyle.bodyLRegular)
//                                        .foregroundColor(.black)
//                                        .lineLimit(1)
//                                        .truncationMode(.tail)
//                                    Spacer()
//                                }
//                                
//                                Text(metadata.description)
//                                    .foregroundColor(Color(hex: "#999999"))
//                                    .customFont(style: TypographyStyle.bodySRegular)
//                                    .lineLimit(2)
//                                
//                                if let imageUrl = metadata.imageUrl, let imageUrlObj = URL(string: imageUrl) {
//                                    AsyncImage(url: imageUrlObj) { image in
//                                        image
//                                            .resizable()
//                                            .scaledToFill()
//                                            .frame(width: 20, height: 20)
//                                            .cornerRadius(8)
//                                    } placeholder: {
//                                        Color.gray.opacity(0.2)
//                                            .frame(width: 20, height: 20)
//                                            .cornerRadius(8)
//                                    }
//                                }
//                            }
//                            .padding(.horizontal)
//                        }
//                    }
//                    
//                    if index < linkListViewModel.linkMetadata.count - 1 {
//                        Divider()
//                            .frame(height: 1)
//                            .background(Color(hex: "#F2F2F2"))
//                            .frame(maxWidth: .infinity)
//                    }
//                }
//            }
//            .navigationTitle("Sources")
//            .navigationBarTitleDisplayMode(.inline)
//            .onAppear {
//                linkListViewModel.setLinks(links)
//            }
//        }
//    }
//}
