//
//  ChatProvileView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 04.02.2025.
//

import SwiftUI

struct ChatProfileView: View {
    @Binding var openChatProfileView: Bool
    @State private var isMuted = false
    @State private var selectedTab = 0
    
    let documents = [
        ("Document 1", "pdf"),
        ("Document 2", "pdf"),
        ("Document 3", "pdf"),
        ("Document 4", "pdf")
    ]
    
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
            
            TabSwitcher(selectedTab: $selectedTab)
            
            TabView(selection: $selectedTab) {
                VStack(alignment: .leading) {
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
                .tag(0)
                
                VStack {
                    ForEach(documents, id: \.0) { document in
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                                .foregroundColor(.blue43)
                            
                            Text(document.0)
                                .font(.system(size: 16))
                                .background(Color.white)
                                .cornerRadius(10)
                                .onTapGesture {
                                    print("Tapped on document: \(document.0)")
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: .infinity)
                    .frame(height: 40)
                    .background(Color.white)
                    .cornerRadius(10)
                    .padding(.horizontal)
                    Spacer()
                }
                .tag(1)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        }
        .background(Color(.grey242))
        .edgesIgnoringSafeArea(.bottom)
        .navigationBarBackButtonHidden(true)
    }
}
