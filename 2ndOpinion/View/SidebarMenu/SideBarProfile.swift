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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading) {
                            Text("\(user.firstName) \(user.lastName)")
                                .font(.headline)
                        }
                        
                        Spacer()
                        
                        Image("arrow_right")
                            .foregroundColor(.gray)
                    }
                    .onTapGesture {
                        closeMenu(.profile)
                    }
                    
                    Spacer().frame(height: 8)
                    
                    Button(action: {
                        // Action for switch account
                    }) {
                        Text("Switch Account")
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
            .shadow(radius: 2)
            
            HStack {
                Image("bookmark")
                    .foregroundColor(.black)
                
                Button("Saved Messages") {
                    closeMenu(.savedMessages)
                }
                .foregroundColor(.black)
                
                Spacer()
                
                Image("arrow_right")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
            .shadow(radius: 2)
        }
        .padding(.top, viewModel.isPlaying ? 85 : 56)
        .padding(.horizontal, 16)
        .background(Color.gray.opacity(0.1).edgesIgnoringSafeArea(.all))
    }
}
