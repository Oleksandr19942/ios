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
    let showButtonSaveChat: Bool
    @Binding var showVoiceChatHeader: Bool
    @State private var isPresentingVoiceChat = false
    
    var body: some View {
        VStack(alignment: .center) {
            HStack {
                Button(action: {
                    focuseFieldKeabord = false
                    focuseField = false
                    showMenu.toggle()
                }) {
                    if showButtonSaveChat {
                        HStack {
                            Image(systemName: "chevron.left")
                                .foregroundColor(Color(hex: "#2B99D2"))
                            Text("Back")
                                .foregroundColor(Color(hex: "#2B99D2"))
                        }
                        .padding(.leading)
                        .frame(height: 36)
                    } else {
                        Image("menu")
                            .padding(.leading)
                            .frame(width: 36, height: 36)
                    }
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
                        .padding(.trailing)
                        .frame(width: 36, height: 36)
                }
                
                Button(action: {
                    isPresentingVoiceChat = true
                }) {
                    Image("call")
                        .padding(.trailing)
                        .frame(width: 36, height: 36)
                }
            }
            .overlay(
                HStack {
                    Text(title)
                        .customFont(style: TypographyStyle.buttonL)
                },
                alignment: .center
            )
            
            Rectangle()
                .fill(Color.grey242)
                .frame(height: 1)
                .edgesIgnoringSafeArea(.horizontal)
        }
        .frame(height: 60)
        .fullScreenCover(isPresented: $isPresentingVoiceChat) {
            VoiceChatView(showVoiceChatHeader: $showVoiceChatHeader)
        }
    }
}
