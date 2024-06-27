//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData

struct ChatView: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    
    @Environment(\.modelContext) private var viewContext
    @Query private var users: [User]
    
    @State private var isOpenAILoading = false
    @State private var isLLAMALoading = false
    @State private var shouldUseOpenAi = true
    
    //TODO: fix it to query properly
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = []
    
    @State private var showMenu: Bool = false
    @State private var openLogIn = false
    
    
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
                    .onAppear() {
                        getSavedMessages()
                    }
                    .foregroundColor(.black)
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
            }.fullScreenCover(isPresented: $openLogIn) {
                LoginView()
            }
        } menuView: { safeArea in
            if let user = self.users.first {
                SideBarMenuView(safeArea, user: user)
            }
        } background: {
            Rectangle()
                .fill(.secondary)
        }
    }
    
    @ViewBuilder
    func ChatInterface() -> some View {
        VStack {
            ScrollView {
                VStack {
                    ForEach(messages, id: \.self) { message in
                        HStack {
                            if message.isUser {
                                Spacer()
                                Text(message.text)
                                    .padding()
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(10)
                                    .padding(.vertical, 2)
                            } else {
                                Text(message.text)
                                    .padding()
                                    .background(Color.green.opacity(0.1))
                                    .cornerRadius(10)
                                    .padding(.vertical, 2)
                                Spacer()
                            }
                        }
                    }
                }
                .padding()
            }
            
            HStack {
                TextField("Type a message", text: $messageText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(.horizontal)
                
                Button {
                    shouldUseOpenAi ? getDoctorsOpinion() : getDoctorsOpinionByLLAMA()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 45, height: 45)
                        .foregroundStyle(Color.primary)
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 16)
        }
    }
    
    private func saveMessage(_ message: ChatMessage) {
        viewContext.insert(message)
        do {
            try viewContext.save()
        } catch {
            fatalError("Faild to save message: \(error)")
        }
    }
    
    private func getSavedMessages() {
        let fetchDescriptor = FetchDescriptor<ChatMessage>(sortBy: [SortDescriptor(\ChatMessage.createdAt)])
        do {
            let savedMessages = try viewContext.fetch(fetchDescriptor)
            savedMessages.forEach { message in
                messages.append(message)
            }
        } catch {
            fatalError("Faild to get messages: \(error)")
        }
    }
    
    private func getDoctorsOpinion() {
        print("getDoctorsOggpinion() exec")
        
        let apiKey = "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"
        let apiModel = "gpt-4"
        
        isOpenAILoading.toggle()
        let user = User(firstName: "Sasha", lastName: "M", ageGroup: "30-35")
        //TODO: fix ChatMessage save functionality to persistant storage
        let message = ChatMessage(chatId: user.chats?.first?.id, text: messageText, isUser: true)
        messages.append(message)
        saveMessage(message)
//        user.chats?.first?.addMessage(message: message)
        messageText = ""
        OpenAI(apiKey: apiKey, apiModel: apiModel).getDoctorsOpinion(user) { result in
            isOpenAILoading.toggle()
            guard !result.isEmpty else { return }
            let responseMessage = ChatMessage(chatId: user.chats?.first?.id, text: result, isUser: false)
            messages.append(responseMessage)
//            user.chats?.first?.addMessage(message: message)
            messageText = ""
            saveMessage(responseMessage)
        }
    }
    
    private func getDoctorsOpinionByLLAMA() {
        //        isLLAMALoading.toggle()
        //        let user = User(firstName: "Sasha", lastName: "M", ageGroup: "30-35")
        
        //        LLAMA().getDoctorsOpinion(user) {
        //            isLLAMALoading.toggle()
        //            guard !messageText.isEmpty else { return }
        //            messages.append(messageText)
        //            messageText = ""
        //        }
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
            Text("HealthKit Data")
            Text("Today's steps \(healthKitManager.stepCountToday)")
            Text("Today's calories \(healthKitManager.caloriesBurnedToday)")
            Text("Height \(healthKitManager.height)")
            Text("Weight \(healthKitManager.weight)")
            Text("DateOfBirth \(healthKitManager.dateOfBirth)")
            Button("Logout") {
                logOut()
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 20)
        .padding(.top, safeArea.top)
        .padding(.bottom, safeArea.bottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    private func logOut() {
        let fetchUserDescriptor = FetchDescriptor<User>(sortBy: [SortDescriptor(\User.id)])
        let fetchChatDescriptor = FetchDescriptor<ChatMessage>(sortBy: [SortDescriptor(\ChatMessage.id)])
        do {
            let users = try viewContext.fetch(fetchUserDescriptor)
            let chats = try viewContext.fetch(fetchChatDescriptor)
            users.forEach { user in
                viewContext.delete(user)
            }
            chats.forEach { chat in
                viewContext.delete(chat)
            }
            try viewContext.save()
            openLogIn = true
            print("User has been logged out")
        } catch {
            fatalError("Faild to logout: \(error)")
        }
        
    }
}

#Preview {
    ChatView()
}
