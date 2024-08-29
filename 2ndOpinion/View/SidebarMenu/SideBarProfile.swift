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
    
    var user: User
    var closeMenu: (NavigationTo) -> Void
    @ObservedObject var viewModel = _ndOpinionApp().viewModel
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
                        
                        Text("\(user.firstName) \(user.lastName)")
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
                Image(systemName: "bookmark")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundColor(.black)
                    .frame(width: 16, height: 20)
                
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
        .padding(.top, viewModel.isPlaying ? 85 : 56)
        .padding(.horizontal, 16)
        .background(Color.gray.opacity(0.1).edgesIgnoringSafeArea(.all))
    }
    
    @ViewBuilder
    func SwitchProfileActionSheetContent() -> some View {
        VStack() {
            Text("Switch account")
                .font(.title)
            
            //TODO: add possible users to login and change it from concrete to abstract implementation
            UserProfileItem()
            
            Spacer()
            Button(action: {
                print("Create new account button clicked")
            }) {
                Text("Create new account")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
    
    @ViewBuilder
    func UserProfileItem() -> some View {
        HStack {
            VStack(alignment: .leading) {
                HStack (spacing: 16) {
                    Image(uiImage: user.avatar?.toImage() ?? .avatarNotSet)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(Circle())
                    
                    Text("\(user.firstName) \(user.lastName)")
                        .font(.headline)
                        .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                        .foregroundColor(Color(hex: "#333333"))
                    
                    Spacer()
                    
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
    }
}

#Preview {
    //    ChatView()
    SideBarProfile(user: User(firstName: "Oleksandr", lastName: "Matviishyn"), closeMenu: {_ in })
}
