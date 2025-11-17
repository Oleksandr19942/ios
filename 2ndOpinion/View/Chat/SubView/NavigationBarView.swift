//
//  NavigationBarView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

extension String {
    func truncatedUnicode(maxLength: Int) -> String {
        return String(self.unicodeScalars.prefix(maxLength)) + (self.count > maxLength ? "..." : "")
    }
}


struct NavigationBarView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var userViewModel: UserViewModel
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
    var onGenerateSummary: (() -> Void)? = nil
    var hideSearchButton: Bool = false
    var showGenerateSummaryButton: Bool = true
    var useChatTopicAsTitle: Bool = false
    var showSearchForTopicOnly: Bool = false
    
    private var shouldShowSearchButton: Bool {
        if showSearchForTopicOnly {
            return useChatTopicAsTitle &&
                   chatViewModel.chat?.topic?.isEmpty == false
        } else {
            return isSearchNextToTitle
        }
    }
    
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
                        summeryViewModel.hideSummaryPopups()
                        chatViewModel.isSelectingMessages = false
                        openSideBar?()
                        showMenu.toggle()
                    }) {
                        if showButtonSaveChat {
                            backButton
                        } else {
                            UserAvatarView()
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
                        summeryViewModel.showSummaryPopupInformation = false
                    }
                    .customFont(style: .bodyLMediumTight)
                    .foregroundColor(.blue43)
                    .padding(.trailing)
                }
                if showGenerateSummaryButton && !showCancelButton  {
                    generateSummaryButton
                }
            }
            .overlay(
                HStack {
                    VStack(spacing: 2) {
                        if useChatTopicAsTitle,
                             let topic = chatViewModel.chat?.topic,
                             !topic.isEmpty {
                            Text(topic.count > 15 ? "\(topic.prefix(15))..." : topic)
                                  .customFont(style: .bodyLSemiCustom)
                                  .padding(.leading, chatViewModel.isSelectingMessages ? 0 : 36)
                                  .lineLimit(1)
                          } else {
                              Text(title)
                                  .customFont(style: .bodyLSemiCustom)
                
                          }
                        if title == "Summary generation".localized && chatViewModel.isSelectingMessages {
                            Text(chatViewModel.selectedMessageIDs.isEmpty
                                 ? "Select message".localized
                                 : String(format: "%d Selected".localized, chatViewModel.selectedMessageIDs.count))
                            .customFont(style: .bodySMedium)
                            .foregroundColor(Color.black.opacity(0.56))
                        }
                    }
                    if shouldShowSearchButton {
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
    
    private var generateSummaryButton: some View {
        Button(action: {
            onGenerateSummary?()
        }) {
            Image(.appBarGs)
                .padding(.trailing)
                .frame(width: 36, height: 36)
        }
    }
}
