//
//  NavigationBarView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

struct NavigationBarView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @Binding var isSearching: Bool
    @Binding var searchText: String
    @Binding var showMenu: Bool
    @Binding var focusedField: Bool
    @Binding var showVoiceChatHeader: Bool
    @FocusState var focusedFieldKeabord: Bool
    
    let title: String
    let showButtonSaveChat: Bool
    let showCallButton: Bool
    let isSearchNextToTitle: Bool
    var openSideBar: (() -> Void)?
    var showCancelButton: Bool = false
    var onCancelSelect: (() -> Void)? = nil
    var hideSearchButton: Bool = false
    
    @State private var isPresentingVoiceChat = false
    @State private var showSubscriptionSheet = false
    
    var body: some View {
        VStack(alignment: .center) {
            HStack {
                if !showCancelButton {
                    Button(action: {
                        focusedFieldKeabord = false
                        focusedField = false
                        hideKeyboard()
                        openSideBar?()
                        showMenu.toggle()
                    }) {
                        if showButtonSaveChat {
                            backButton
                        } else {
                            Image(.menu)
                                .padding(.leading)
                                .frame(width: 36, height: 36)
                        }
                    }
                }
                Spacer()
                
                if !isSearchNextToTitle && !hideSearchButton {
                    searchButton
                }
                
                if showCallButton {
                    callButton
                }
                if showCancelButton {
                    Button("Cancel".localized) {
                        onCancelSelect?()
                    }
                    .foregroundColor(.blue43)
                    .padding(.trailing)
                }
            }
            .overlay(
                HStack {
                    Text(title)
                        .customFont(style: TypographyStyle.buttonL)
                        .padding(.leading, isSearchNextToTitle ? 36 : 0)
                    if isSearchNextToTitle {
                        searchButton
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if isSearchNextToTitle && !showCancelButton {
                        isSearching.toggle()
                        focusedField = isSearching
                        if !isSearching {
                            searchText = ""
                        }
                    }
                },
                alignment: .center
            )
        }
        .frame(height: 40)
        .fullScreenCover(isPresented: $isPresentingVoiceChat) {
            VoiceChatView(showVoiceChatHeader: $showVoiceChatHeader)
        }
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                .presentationDragIndicator(.visible)
        }
    }
    
    private var backButton: some View {
        HStack {
            Image(.arrowLeft)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
            Text("Back".localized)
                .foregroundColor(Color(hex: "#2B99D2"))
        }
        .padding(.leading)
        .frame(height: 36)
    }
    
    @ViewBuilder
    private var searchButton: some View {
        if !showCancelButton {
            Button(action: {
                isSearching.toggle()
                focusedField = isSearching
                if !isSearching {
                    searchText = ""
                }
            }) {
                if isSearchNextToTitle {
                    Image(.arrowRightGray)
                        .padding(.leading, -20)
                        .frame(width: 36, height: 36)
                } else {
                    Image(.search)
                        .padding(.trailing)
                        .frame(width: 36, height: 36)
                }
            }
        }
    }
    
    private var callButton: some View {
        Button(action: {
            if subscriptionViewModel.isPremiumUser {
                isPresentingVoiceChat = true
            } else {
                showSubscriptionSheet = true
            }
        }) {
            Image(.call)
                .padding(.trailing)
                .frame(width: 36, height: 36)
        }
    }
}
