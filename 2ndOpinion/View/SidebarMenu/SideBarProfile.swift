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
    @State private var openSavedMessages = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button (action: {
                closeMenu(.profile)
            }) {
                HStack {
                    VStack(alignment: .leading) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                            
                            Text("\(user.firstName) \(user.lastName)")
                                .font(.headline)
                                .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                        }
                        
                        Spacer().frame(height: 8)
                        
                        Text("Switch Account")
                            .font(.subheadline)
                            .foregroundColor(.blue)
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
            
            Button (action: {
                closeMenu(.profile)
            }) {
                HStack {
                    VStack(alignment: .leading) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                            
                            Text("\(user.firstName) \(user.lastName)")
                                .font(.headline)
                                .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                        }
                        
                        Spacer().frame(height: 8)
                        
                        Text("Switch Account")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                    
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
            
            Button (action: {
                closeMenu(.profile)
            }) {
                HStack {
                    VStack(alignment: .center) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                            
                            Text("\(user.firstName) \(user.lastName)")
                                .font(.headline)
                                .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                        }
                        
                        Divider()
                        
                        Spacer().frame(height: 8)
                        
                        Text("Switch Account")
                            .font(.subheadline)
                            .foregroundColor(.blue)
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
            
            Button (action: {
                closeMenu(.savedMessages)
            }) {
                HStack {
                    Image(systemName: "bookmark")
                        .foregroundColor(.black)
                    
                    Text("Saved Messages")
                    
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
        .padding(.top, 56)
        .padding(.horizontal, 16)
        .background(Color.white.edgesIgnoringSafeArea(.all))
    }
}

#Preview {
    //    ChatView()
    SideBarProfile(user: User(firstName: "Oleksandr", lastName: "Matviishyn"), closeMenu: {_ in })
}
