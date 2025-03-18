//
//  SideBarProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import Foundation
import SwiftUI

struct SideBarProfile: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    var user: UserDataModel
    var closeMenu: (NavigationTo) -> Void
    @State private var openSavedMessages = false
    @State private var showUserSelector = false
    @State private var showChildProfile = false
    @State private var showChatScreen = false
    @State private var accountCount: Int = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            UserProfileMenuItem()
            SavedMessagesMenuItem()
            //TODO: temporary hide Medical Records to deploy it to AppStore
//            MedicalRecordsItem()
            Sources()
            Spacer()
        }
        .padding(.top, 48)
        .padding(.horizontal, 16)
        .background(Color.white.edgesIgnoringSafeArea(.all))
    }
    
    @ViewBuilder
    func UserProfileMenuItem() -> some View {
        Button (action: {
            closeMenu(.profile)
        }) {
            HStack {
                VStack(alignment: .leading) {
                    HStack (spacing: 16) {
                        Image(uiImage: user.avatar?.toImage() ?? .avatarNotSet)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 36, height: 36)
                            .clipShape(Circle())
                        
                        Text(userViewModel.user?.displayableName ?? "")
                            .customFont(style: TypographyStyle.h5Bold)
                            .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    
//                    Spacer().frame(height: 16)
//                    
//                    Button(action: {
//                        print("Clicked")
//                        showUserSelector.toggle()
//                    }) {
//                        Text(userViewModel.associatedAccounts.count <= 1 ? "Add Child" : "Switch Account")
//                            .font(.subheadline)
//                            .foregroundColor(.blue)
//                    }
//                    .sheet(isPresented: $showUserSelector) {
//                        SwitchProfileActionSheetContent()
//                    }
                }
            }
            .padding(.trailing)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    func SavedMessagesMenuItem() -> some View {
        Button (action: {
            closeMenu(.savedMessages)
        }) {
            HStack (spacing: 12) {
                Image(.icBookmarkPr)
                
                Text("My Notes")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            .padding(.trailing)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    func MedicalRecordsItem() -> some View {
        Button (action: {
            closeMenu(.medicalRecords)
        }) {
            HStack (spacing: 12) {
                Image(.icMedical)
                
                Text("Medical Records")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            .padding(.trailing)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    func Sources() -> some View {
        Button (action: {
            closeMenu(.sources)
        }) {
            HStack (spacing: 12) {
                Image(.icSources)
                
                Text("Sources")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            .padding(.trailing)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    func SwitchProfileActionSheetContent() -> some View {
        VStack {
            Text(userViewModel.associatedAccounts.count <= 1 ? "Add Child" : "Switch Account")
                .customFont(style: TypographyStyle.bodyLRegular)
            
            if userViewModel.isLoading {
                CustomProgressView()
            } else {
                ScrollView {
                    ForEach(userViewModel.associatedAccounts) { user in
                        Button(action: {
//                            Task {
//                                userViewModel.switchAccount(selectedAccount: user)
//                                if let userID = userViewModel.activeAccount?.id {
//                                    try await userViewModel.fetchUserByID(userID)
//                                    await MainActor.run {
//                                        showChatScreen = true
//                                    }
//                                }
//                            }
                            chatViewModel.clearChatData()
                        }) {
                            UserProfileItem(user: user)
                                .padding()
                                .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
                                )
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            Spacer()
            Button(action: {
                showChildProfile = true
            }) {
                Text(userViewModel.associatedAccounts.count <= 1 ? "Add Child Account" : "Create New Account")
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("blue43"))
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .onAppear {
            Task {
                await userViewModel.fetchAssociatedAccounts()
            }
        }
        .padding()
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showChildProfile) {
            ChildProfile()
        }
        .fullScreenCover(isPresented: $showChatScreen) {
            ChatView()
        }
    }
    
    @ViewBuilder
    func UserProfileItem(user: UserDataModel) -> some View {
        HStack {
            VStack(alignment: .leading) {
                HStack(spacing: 16) {
                    // Avatar Image
                    let avatarImage = user.avatar?.toImage() ?? .avatarNotSet
                    Image(uiImage: avatarImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(Circle())
                    
                    // Display Name or Full Name
                    let displayName = user.displayName ?? "\(user.firstName ?? "") \(user.lastName ?? "")"
                    Text(displayName)
                        .font(.headline)
                        .lineLimit(1)
                        .foregroundColor(Color(hex: "#333333"))
                    
                    Spacer()
                    
                    if user.id == userViewModel.activeAccount?.id {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                    
                }
            }
        }
        .padding(.vertical)
    }
}
