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
    @Environment(\.modelContext) private var viewContext
    @Query private var historyMessages: [ChatMessageModelData]
    
    @StateObject var healthKitManager = HealthKitManager.shared
    
    @StateObject var chatViewModel = ChatViewModel()
    @StateObject var userViewModel = UserViewModel()

    @State private var forceUpdate = false
    @State private var isOpenAILoading = false
    @State private var isLLAMALoading = false
    
    @State private var messageText: String = ""
    @State private var messages: [ChatMessageModelData] = []
    
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var isLoading = false
    
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var focuseField = false
    @State private var selectedResultIndex: Int?
    
    @FocusState private var focuseField1: Bool
    
    var body: some View {
        AnimatedSideBar(
            rotatesWhenExpands: false,
            disableInteraction: true,
            sideMenuWidth: 320,
            cornerRadius: 0,
            showMenu: $showMenu
        ) { safeArea in
            NavigationStack {
                ZStack {
                    VStack {
                        if isSearching {
                            SearchBarView(searchText: $searchText, isSearching: $isSearching)
                            Spacer()
                        } else {
                            NavigationBarView(isSearching: $isSearching,
                                              searchText: $searchText,
                                              showMenu: $showMenu,
                                              focuseField: $focuseField,
                                              title: "Doctor AI")
                            Spacer()
                        }
                        ChatInterface()
                            .onAppear() {
                                Task {
                                    //TODO: cleanup debug purpose only
                                    await chatViewModel.fetchAllChats()
//                                    await userViewModel.profile()
//                                    await userViewModel.profileCustomQuery()
                                }
                                getSavedLocalMessages()
                            }
//                            .onChange(of: healthKitManager.isDataFetched) {
//                                guard let user = users.first else { return }
//                                
//                                let totalNumberOfAlcoholicBeverages = healthKitManager.numberOfAlcoholicBeveragesSamples.reduce(0.0) { (result, sample) in
//                                    result + sample.numberOfAlcoholicBeverages
//                                }
//                                let totalNumberOfActivityBeverages = healthKitManager.stepCountSamples.reduce(0.0) { (result, sample) in
//                                    result + sample.stepCount
//                                }
//                                let medicalConditions = healthKitManager.medicalConditions.map { $0.condition }.joined(separator: ", ")
//                                let medications = healthKitManager.medications.map { $0.medication }.joined(separator: ", ")
//                                let allergies = healthKitManager.allergies.map { $0.allergy }.joined(separator: ", ")
//                                
//                                let alcoholType = AlcoholConsumptionTypes.getTypeByValue(totalNumberOfAlcoholicBeverages)
//                                let activityType = ActivityLevelTypes.getTypeByValue(totalNumberOfActivityBeverages)
//                                
//                                user.update(
//                                    alcohol: user.alcohol == "" ? alcoholType.rawValue : user.alcohol,
//                                    activity: user.activity == "" ? activityType.rawValue : user.activity,
//                                    height: user.height == "" ? String(healthKitManager.height) : user.height,
//                                    weight: user.weight == "" ? String(healthKitManager.weight) : user.weight,
//                                    medicalConditions: user.medicalConditions == "" ? medicalConditions : user.medicalConditions,
//                                    medications: user.medications == "" ? medications : user.medications,
//                                    allergies: user.allergies == "" ? allergies : user.allergies
//                                )
//                            }
                    }
                }
            }
        }
        menuView: { safeArea in
            if let user = self.userViewModel.user {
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
            if let user = userViewModel.user {
                UserProfile(user: user)
            }
        }
        .fullScreenCover(isPresented: $openSavedMessages) {
            SavedMessagesView()
        }
    }
    
    var searchResults: [ChatMessageModelData] {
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
    func MessageStatusBar(message: ChatMessageModelData) -> some View {
        HStack {
            if message.isBookmarked {
                Text("Saved")
                    .font(.caption)
            }
            if let status = message.likeStatus {
                Image(status.rawValue)
                    .frame(width: 42, height: 36)
                    .background(Color(hex: "EBF5FF"))
                    .cornerRadius(16)
            }
        }
    }
    
    @ViewBuilder
    func ChatInterface() -> some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        VStack {
                            ForEach(messages, id: \.self) { message in
                                HStack {
                                    if message.isUser {
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            HighlightedText(message: message.text, searchText: searchText)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Color(hex: "EBF5FF"))
                                                .cornerRadius(16)
                                                .contextMenu {
                                                    contextMenuOptions(message: message)
                                                }
                                            MessageStatusBar(message: message)
                                        }
                                        .padding(.leading, 60)
                                        .padding(.top, 8)
                                    } else {
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading) {
                                                if messages.last == message && isLoading {
                                                    ProgressView()
                                                }
                                                HighlightedText(message: message.text, searchText: searchText)
                                                    .padding(.vertical, 2)
                                                    .padding(.horizontal, 12)
                                                    .background(Color(.systemGray6))
                                                    .cornerRadius(16)
                                                    .contextMenu {
                                                        contextMenuOptions(message: message)
                                                    }
                                                MessageStatusBar(message: message)
                                            }
                                            .frame(minWidth: 50, minHeight: 50)
                                        }
                                        .padding(.top, 8)
                                    }
                                }
                                .id(message.id)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .defaultScrollAnchor(.bottom)
                    .onTapGesture {
                        self.hideKeyboard()
                    }
                    .onChange(of: searchText) { newValue in
                        isSearching = !newValue.isEmpty
                        scrollToFirstMatch(scrollViewProxy)
                        if newValue.isEmpty {
                            selectedResultIndex = nil
                        } else {
                            selectedResultIndex = 0
                        }
                    }
                    .onChange(of: messages.count) {
                        scrollToBottom(scrollViewProxy)
                    }
                    .onChange(of: isLoading) {
                        if !isLoading {
                            scrollToBottom(scrollViewProxy)
                        }
                    }
                    .onChange(of: forceUpdate) {
                        scrollToBottom(scrollViewProxy)
                    }
                    .onChange(of: selectedResultIndex) { index in
                        if let index = index {
                            let result = searchResults[index]
                            scrollViewProxy.scrollTo(result.id, anchor: .top)
                        }
                    }
                }
                VStack(spacing: 0) {
                    if !searchText.isEmpty && !searchResults.isEmpty {
                        HStack {
                            Image(.countSearch)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 20, maxHeight: 20)
                                .padding(.trailing, 8)
                                .padding(.leading, 16)
                            
                            if let selectedIndex = selectedResultIndex {
                                Text("\(selectedIndex + 1) of \(searchResults.count)")
                                    .font(.subheadline)
                            }
                            
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: 44)
                        .background(Color(hex: "E6E8E5"))
                    }
                    
                    if searchText.isEmpty || searchResults.isEmpty {
                        HStack {
                            TextField("Message", text: $messageText, axis: .vertical)
                                .textFieldStyle(PlainTextFieldStyle())
                                .padding(.horizontal)
                                .frame(minHeight: 40)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color(.grey242), lineWidth: 1)
                                )
                                .lineLimit(1...10)
                                .focused($focuseField1, equals: true)
                                .onAppear {
                                    DispatchQueue.main.asyncAfter(deadline: .now()) {
                                        self.focuseField = true
                                    }
                                }
                            
                            if !messageText.isEmpty {
                                Button {
                                    getDoctorsOpinion()
                                } label: {
                                    Image("send")
                                }
                                .transition(.opacity)
                                .animation(.easeInOut(duration: 0.3), value: messageText.isEmpty)
                            }
                        }
                        .padding(.bottom, 16)
                        .padding(.horizontal, 20)
                    }
                }
                
            }
            if !searchText.isEmpty && !searchResults.isEmpty {
                SearchNavigationView(
                    selectedResultIndex: $selectedResultIndex,
                    searchResultsCount: searchResults.count,
                    onPrevious: {
                        if let currentIndex = selectedResultIndex, currentIndex > 0 {
                            selectedResultIndex = currentIndex - 1
                        } else if selectedResultIndex == nil {
                            selectedResultIndex = 0
                        }
                    },
                    onNext: {
                        if let currentIndex = selectedResultIndex, currentIndex < searchResults.count - 1 {
                            selectedResultIndex = currentIndex + 1
                        } else if selectedResultIndex == nil {
                            selectedResultIndex = 0
                        }
                    }
                )
            }
        }
    }
    
    private func contextMenuOptions(message: ChatMessageModelData) -> some View {
        Group {
            Button(action: {
                UIPasteboard.general.setValue(
                    message.text,
                    forPasteboardType: UTType.plainText.identifier
                )
            }) {
                Label("Copy", systemImage: "doc.on.doc")
            }
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    message.isBookmarked.toggle()
                }
            }) {
                Label("Bookmark", systemImage: message.isBookmarked ? "bookmark.fill" : "bookmark")
            }
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    message.likeStatus = message.likeStatus == .like ? nil : .like
                }
            }) {
                Label("Like", systemImage: "hand.thumbsup")
            }
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    message.likeStatus = message.likeStatus == .dislike ? nil : .dislike
                }
            }) {
                Label("Dislike", systemImage: "hand.thumbsdown")
            }
        }
    }
    
    private func scrollToFirstMatch(_ scrollViewProxy: ScrollViewProxy) {
        if let firstMatch = messages.first(where: { $0.text.localizedCaseInsensitiveContains(searchText) }) {
            scrollViewProxy.scrollTo(firstMatch.id, anchor: .top)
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
    
    private func saveMessageLocal(_ message: ChatMessageModelData) {
        viewContext.insert(message)
        do {
            try viewContext.save()
        } catch {
            fatalError("Faild to save message: \(error)")
        }
    }
    
    private func getSavedLocalMessages() {
        let userIdString = userViewModel.users.first?.id
        guard let userIdString = userIdString else {
            print("User ID is not available.")
            return
        }

        guard let userId = UUID(uuidString: userIdString) else {
            print("Invalid User ID format.")
            return
        }

        let fetchDescriptor = FetchDescriptor<ChatMessageModelData>(sortBy: [SortDescriptor(\ChatMessageModelData.createdAt)])
        
        do {
            let savedMessages = try viewContext.fetch(fetchDescriptor)
            
            if savedMessages.isEmpty {
                let chat = ChatModelData(userId: userId, topic: userIdString)
                let startMessage = ChatMessageModelData(
                    chatId: chat.id,
                    text: "Hello, welcome to 2ndOpinion. My name is Dr.AI. Please, remember that I am not a real doctor and my assessment is not a medical diagnosis. If you’re experiencing serious symptoms, please contact emergency services. How may I help you today?",
                    isUser: false
                )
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
            print("Failed to get messages: \(error)")
        }
    }

    private func getDoctorsOpinion() {
        guard let user = userViewModel.users.first, !messageText.isEmpty else { return }
        guard let chat = chatViewModel.chats.first else { return }
        print("getDoctorsOggpinion() exec")
        
        isOpenAILoading.toggle()
        //TODO: fix ChatMessage save functionality to persistant storage
        let historyMessages = Array(messages.suffix(30))
        //TODO: fix it
        let message = ChatMessageModelData(chatId: UUID(uuidString: chat.id), text: messageText, isUser: true)
        messages.append(message)
        saveMessageLocal(message)
        
        var updatedChat = chatViewModel.chats.first
      //TODO: remove it after the test
        updatedChat?.topic = "New Topic"
        
        Task {
//            await chatViewModel.sendMessage(message: message.text)
//            await userViewModel.updateUser(userData: userViewModel.user ?? User())
            await chatViewModel.updateChat(chat: updatedChat!)
            
//            await chatViewModel.sendMessageCustomQuery(message: message.text, chatId: "af5d33da-edaf-4973-bfb9-32ac97fa4350")
        }
        
        //Adding new doctor's message
        let responseMessage = ChatMessageModelData(chatId: UUID(uuidString: chat.id), text: "", isUser: false)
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
