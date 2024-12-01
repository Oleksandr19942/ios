//
//  SideBarProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import Foundation
import SwiftUI

enum NavigationTo {
    case profile
    case savedMessages
}

struct SideBarProfile: View {
    @EnvironmentObject var userViewModel: UserViewModel
    var user: User
    var closeMenu: (NavigationTo) -> Void
    @State private var openSavedMessages = false
    @State private var showUserSelector = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            UserProfileMenuItem()
            
            SavedMessagesMenuItem()
            
            Spacer()
            
            HStack (spacing: 16) {
                Text("v \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String)")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            .padding(.bottom, 32)
            .frame(
                minWidth: 0,
                maxWidth: .infinity,
                alignment: .center
            )
        }
        .padding(.top, 64)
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
                            .frame(width: 48, height: 48)
                            .clipShape(Circle())
                        
                        Text(userViewModel.user?.displayName ?? "")
                            .font(.headline)
                            .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                            .foregroundColor(Color(hex: "#333333"))
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    
                    Spacer().frame(height: 16)
                    
                    Button(action: {
                        print("Clicked")
                        showUserSelector.toggle()
                    }) {
                        Text("Switch Account")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                    .sheet(isPresented: $showUserSelector) {
                        SwitchProfileActionSheetContent()
                    }
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    func SavedMessagesMenuItem() -> some View {
        Button (action: {
            closeMenu(.savedMessages)
        }) {
            HStack (spacing: 12) {
                Image(.icBookmark)
                
                Text("Saved Messages")
                    .foregroundColor(Color(hex: "#333333"))
                
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    func SwitchProfileActionSheetContent() -> some View {
        VStack() {
            Text("Switch account")
                .font(.title)
            
            if userViewModel.isLoading {
                ProgressView("Loading accounts...")
            } else if let error = userViewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
            } else {
                ForEach(userViewModel.associatedAccounts) { user in
                    UserProfileItem(user: user)
                }
            }
            
            Spacer()
            Button(action: {
                print("Create new account button clicked")
                Task {
                    await userViewModel.addAssociatedAccount(account: User(firstName: "Sasha", lastName: "Test2", email: ""))
                }
            }) {
                Text("Create new account")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .onAppear() {
            Task {
                await userViewModel.fetchAssociatedAccounts()
            }
        }
        .padding()
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
    
    @ViewBuilder
    func UserProfileItem(user: User) -> some View {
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
                    
                    // Checkmark
                    if user.id == userViewModel.activeAccount?.id {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                    
                }
            }
        }
        .padding()
    }
}

#Preview {
    SideBarProfile(user: User(firstName: "Oleksandr", lastName: "Matviishyn"), closeMenu: {_ in })
}
