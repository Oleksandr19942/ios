//
//  NavigationBarView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

struct NavigationBarView: View {
    @Binding var isSearching: Bool
    @Binding var searchText: String
    @Binding var showMenu: Bool
    @Binding var focuseField: Bool
    @FocusState var focuseFieldKeabord: Bool
    let title: String
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea(edges: .top)
            
            HStack {
                Button(action: {
                    focuseFieldKeabord = false
                    focuseField = false
                    showMenu.toggle()
                }) {
                    Image("menu")
                        .padding()
                }
                Spacer()
                
                Button(action: {
                    isSearching.toggle()
                    if isSearching {
                        focuseField = true
                    } else {
                        searchText = ""
                    }
                }) {
                    Image("search")
                        .padding()
                }
            }
            Text(title)
                .font(.headline)
                .foregroundColor(.black)
        }
        .frame(height: 44)
    }
}
