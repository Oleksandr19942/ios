//
//  SearchBarView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

struct SearchBarView: View {
    @Binding var searchText: String
    @Binding var isSearching: Bool
    @Binding var isSearchActive: Bool

    var body: some View {
        VStack {
            HStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                        .padding(.leading, 8)

                    TextField("Search", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .frame(height: 35)
                        .background(Color.clear)
                        .foregroundColor(.black)

                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                                .padding(.trailing, 10)
                        }
                    }
                }
                .frame(height: 40)
                .background(Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color("grey242"), lineWidth: 1)
                )
                Button(action: {
                    isSearching = false
                    isSearchActive = false
                    searchText = ""
                }) {
                    Text("Cancel")
                        .foregroundColor(Color(hex: "#2B99D2"))
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .background(Color.white)
        .transition(.move(edge: .top))
    }
}
