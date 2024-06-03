//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData

struct ChatView: View {
    
    @Query private var users: [User]
    
    @State private var isOpenAILoading = false
    
    @State private var messageText: String = ""
    @State private var messages: [String] = []
    
    @State private var showMenu: Bool = false
    
    var body: some View {
        AnimatedSideBar(
            rotatesWhenExpands: false,
            disableInteraction: true,
            sideMenuWidth: 300,
            cornerRadius: 25,
            showMenu: $showMenu
        ) { safeArea in
            NavigationStack {
                ChatInterface()
                    .navigationTitle("ChatName")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button(action: { showMenu.toggle() }, label: {
                                Image(systemName: showMenu ? "xmark" : "line.3.horizontal")
                                    .foregroundStyle(Color.primary)
                                    .contentTransition(.symbolEffect)
                            })
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(action: { print("New chat clicked") }, label: {
                                Image(systemName: "square.and.pencil")
                                    .foregroundStyle(Color.primary)
                                    .contentTransition(.symbolEffect)
                            })
                        }
                    }
            }
        } menuView: { safeArea in
            SideBarMenuView(safeArea, user: self.users.first!)
        } background: {
            Rectangle()
                .fill(.secondary)
        }
    }
    
    @ViewBuilder
    func ChatInterface() -> some View {
        VStack {
            ScrollView {
                VStack(alignment: .leading) {
                    ForEach(messages, id: \.self) { message in
                        Text(message)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 2)
                    }
                }
            }
            .padding()
            
            HStack {
                TextField("Type a message", text: $messageText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(.horizontal)
                
                Button{
                    getDoctorsOpinion()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 45, height: 45)
                        .foregroundStyle(Color.primary)
                }
                .padding(.horizontal)
            }
            .padding(.bottom)
        }
    }
    
    private func getDoctorsOpinion() {
        print("getDoctorsOpinion() exec")
        
        let apiKey = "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"
        let apiModel = "gpt-4"
        
        isOpenAILoading.toggle()
        let user = User(firstName: "Sasha", lastName: "M", ageGroup: "30-35")
        
        OpenAI(apiKey: apiKey, apiModel: apiModel).getDoctorsOpinion(user) {
            isOpenAILoading.toggle()
            guard !messageText.isEmpty else { return }
            messages.append(messageText)
            messageText = ""
        }
    }
    
    @ViewBuilder
    func SideBarMenuView(_ safeArea: UIEdgeInsets, user: User) -> some View {
        
        VStack (alignment: .center, spacing: 12) {
            Image(systemName: "person.circle")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundStyle(Color.primary)
            
            if let user = users.first, !user.firstName.isEmpty, !user.lastName.isEmpty {
                Text("\(user.firstName) \(user.lastName)")
            }
            Text("Placeholder")
            Text("Logout")
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 20)
        .padding(.top, safeArea.top)
        .padding(.bottom, safeArea.bottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    ChatView()
}
