//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData
import Amplify
import UniformTypeIdentifiers

struct ChatView: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @State private var forceUpdate = false
    
    @Environment(\.modelContext) private var viewContext
    @Query private var users: [User]
    
    @State private var isOpenAILoading = false
    @State private var isLLAMALoading = false
    
    //TODO: fix it to query properly
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = []
    
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var openCallPage = false
    @State private var isLoading = false
    
    @State private var searchText = ""
    
    @FocusState private var focuseField: Bool
    
    var body: some View {
        AnimatedSideBar(
            rotatesWhenExpands: false,
            disableInteraction: true,
            sideMenuWidth: 320,
            cornerRadius: 0,
            showMenu: $showMenu
        ) { safeArea in
            NavigationStack {
                ChatInterface()
                    .onAppear() {
                        getSavedLocalMessages()
                    }
                    .foregroundColor(.black)
                    .navigationTitle("Dr. AI")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbarBackground(Color.white, for: .navigationBar)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button(action: {
                                focuseField = false
                                showMenu.toggle()
                            }, label: {
                                Image("menu")
                            })
                        }
                        ToolbarItemGroup(placement: .topBarTrailing) {
                            Spacer().frame(width: 8)
                            Button {
                                openCallPage = true
                            } label: {
                                Image("phone")
                            }
                        }
                    }
            }
            .searchable(text: $searchText, placement: .automatic)
        } menuView: { safeArea in
            if let user = self.users.first {
                SideBarProfile(user: user, closeMenu: { navigationTo in
                    showMenu = false
                    switch navigationTo {
                    case .profile:
                        openUserProfile = true
                    case .savedMessages:
                        openSavedMessages = true
                    }
                })
            }
        } background: {
            Rectangle()
                .fill(Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255))
        }
        .fullScreenCover(isPresented: $openUserProfile) {
            UserProfile(user: users.first)
        }
        .fullScreenCover(isPresented: $openSavedMessages) {
            SavedMessages()
        }
        .fullScreenCover(isPresented: $openCallPage) {
            CallPage(forceUpdate: $forceUpdate)
        }
    }
    
    var searchResults: [ChatMessage] {
        if searchText.isEmpty {
            return messages
        } else {
            return messages.filter { message in
                if let content = message.content, !content.isEmpty {
                    return content.localizedCaseInsensitiveContains(searchText)
                } else {
                    return message.text.localizedCaseInsensitiveContains(searchText)
                }
            }
        }
    }
    
    @ViewBuilder
    func ChatInterface() -> some View {
        VStack {
            ScrollViewReader { scrollViewProxy in
                ScrollView {
                    VStack {
                        ForEach(searchResults, id: \.self) { message in
                            HStack {
                                if message.isUser {
                                    Spacer()
                                    VStack(alignment: .trailing) {
                                        HighlightedText(message: message.text, searchText: searchText)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Color("grey242"))
                                            .cornerRadius(16)
                                        if let status = message.likeStatus {
                                            Image(status.rawValue)
                                                .frame(width: 42, height: 36)
                                                .background(Color("grey242"))
                                                .cornerRadius(16)
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 12)
                                        }
                                    }
                                } else {
                                    HStack(alignment: .top) {
                                        Image("dr_avatar")
                                            .frame(width: 28, height: 28)
                                        VStack(alignment: .leading) {
                                            if messages.last == message && isLoading {
                                                ProgressView()
                                            }
                                            HighlightedText(message: message.text, searchText: searchText)
                                                .padding(.vertical, 2)
                                            if let status = message.likeStatus {
                                                HStack {
                                                    Image(status.rawValue)
                                                        .frame(width: 42, height: 36)
                                                        .background(Color("grey242"))
                                                        .cornerRadius(16)
                                                        .padding(.vertical, 8)
                                                        .padding(.horizontal, 12)
                                                }
                                            }
                                        }
                                        .frame(minWidth: 50, minHeight: 50)
                                    }
                                    Spacer()
                                }
                            }
                            .id(message.id) //Important for scroll
                            .contextMenu {
                                ContextMenuMessage(
                                    onCopy: {
                                        UIPasteboard.general.setValue(
                                            message.text,
                                            forPasteboardType: UTType.plainText.identifier
                                        )
                                    },
                                    onSave: {
                                        let message = SavedMessage(text: message.text, isUser: message.isUser)
                                        saveMessage(message)
                                    },
                                    onLike: {
                                        withAnimation(.linear(duration: 0.5)) {
                                            message.likeStatus = message.likeStatus == .like ? nil : .like
                                        }
                                    },
                                    onDislike: {
                                        withAnimation(.linear(duration: 0.5)) {
                                            message.likeStatus = message.likeStatus == .dislike ? nil : .dislike
                                        }
                                    }
                                )
                            }
                        }
                    }
                    .padding()
                }
                .defaultScrollAnchor(focuseField ? .bottom : nil)
                .onTapGesture {
                    focuseField = false
                }
                .onChange(of: messages.count) {
                    scrollToBottom(scrollViewProxy)
                }
                .onChange(of: isLoading) {
                    if !isLoading {
                        scrollToBottom(scrollViewProxy)
                    }
                    print("isLoading: \(isLoading)")
                }
                .onChange(of: forceUpdate) {
                    guard forceUpdate else { return }
                    getSavedLocalMessages()
                    scrollToBottom(scrollViewProxy)
                }
            }
            
            HStack {
                Spacer().frame(width: 20)
                TextField("Write something down", text: $messageText, axis: .vertical)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(.horizontal)
                    .frame(minHeight: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color("grey242"), lineWidth: 1)
                    )
                    .lineLimit(1...10)
                    .focused($focuseField, equals: true)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                          self.focuseField = true
                        }
                      }
                
                Button {
                    getDoctorsOpinion()
                } label: {
                    Image("send")
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 16)
        }
    }
    
    private func scrollToBottom(_ scrollViewProxy: ScrollViewProxy) {
        guard !messages.isEmpty else { return }
        withAnimation {
            scrollViewProxy.scrollTo(
                messages[messages.count - 1].id,
                anchor: .bottom
            )
        }
    }
    
    private func saveMessage(_ message: SavedMessage) {
        viewContext.insert(message)
        do {
            try viewContext.save()
        } catch {
            fatalError("Faild to save message: \(error)")
        }
    }
    
    private func saveMessageLocal(_ message: ChatMessage) {
        viewContext.insert(message)
        do {
            try viewContext.save()
        } catch {
            fatalError("Faild to save message: \(error)")
        }
    }
    
    private func getSavedLocalMessages() {
        let fetchDescriptor = FetchDescriptor<ChatMessage>(sortBy: [SortDescriptor(\ChatMessage.createdAt)])
        do {
            let savedMessages = try viewContext.fetch(fetchDescriptor)
            if savedMessages.isEmpty {
                let startMessage = ChatMessage(chatId: users.first?.chats?.first?.id, text: "Hello, welcome to 2ndOpinion. My name is Dr.AI. Please, remember that I am not a real doctor and my assessment is not a medical diagnosis. If you’re experiencing serious symptoms, please contact emergency services. How may I help you today?", isUser: false)
                messages.append(startMessage)
                saveMessageLocal(startMessage)
            } else {
                messages.removeAll()
                savedMessages.forEach { message in
                    messages.append(message)
                    guard message.isUser else { return }
                    print(message.text)
                }
            }
        } catch {
            fatalError("Faild to get messages: \(error)")
        }
    }
    
    private func getDoctorsOpinion() {
        guard let user = users.first, !messageText.isEmpty else { return }
        print("getDoctorsOggpinion() exec")
        
        isOpenAILoading.toggle()
        //TODO: fix ChatMessage save functionality to persistant storage
        let historyMessages = Array(messages.suffix(20))
        let message = ChatMessage(chatId: user.chats?.first?.id, text: messageText, isUser: true)
        messages.append(message)
        saveMessageLocal(message)
        
        //Adding new doctor's message
        let responseMessage = ChatMessage(chatId: user.chats?.first?.id, text: "", isUser: false)
        messages.append(responseMessage)
        OpenAI(apiKey: Constants.apiKey, apiModel: Constants.apiModel)
            .getDoctorsOpinion(
                messageText,
                user,
                historyMessages: historyMessages,
                onLoading: { value in isLoading = value }
            ) { result in
                isOpenAILoading.toggle()
                guard !result.isEmpty else {
                    if let newMessage = messages.firstIndex(of: responseMessage) {
                        messages.remove(at: newMessage)
                    }
                    return
                }
                responseMessage.text = result
                messageText = ""
                saveMessageLocal(responseMessage)
            }
        messageText = ""
    }
}

#Preview {
    ChatView()
}
