//
//  ChatProvileView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 04.02.2025.
//

import SwiftUI

struct ChatProvileView: View {
    @Binding var openChatProfileView: Bool
    @State private var isMuted = false
    
    var body: some View {
        VStack {
            BackButtonView(dismiss: { openChatProfileView = false })
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top)
            
            Image(.doctor)
                .resizable()
                .scaledToFit()
                .clipShape(Circle())
                .frame(width: 80, height: 80)
                .padding(.top)
            
            Text("Doctor AI")
                .font(.system(size: 30))
                .bold()
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
            
            HStack(spacing: 12) {
                CustomButton(imageName: "call", text: "Call") {
                    print("Information tapped")
                }
                CustomButton(imageName: isMuted ? "unmute" : "mute",
                             text: isMuted ? "Unmute" : "Mute") {
                    isMuted.toggle()
                }
                CustomButton(imageName: "search", text: "Search") {
                    print("Profile tapped")
                }
            }
            .padding(.top, 8)
            .padding(.horizontal)
            
            Text("About")
                .font(.system(size: 28))
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading)
                .padding(.vertical)
            
            Text(Constants.aboutDoctor)
                .font(.system(size: 16))
                .foregroundColor(.black)
                .multilineTextAlignment(.leading)
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .padding(.horizontal)
            Spacer()
        }
        .background(Color(.grey242))
        .edgesIgnoringSafeArea(.bottom)
        .navigationBarBackButtonHidden(true)
    }
}
