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
    
    @Query private var users: [UserModelData]
    @Query private var historyMessages: [ChatMessageModelData]
    
    @StateObject var healthKitManager = HealthKitManager.shared
    @ObservedObject var viewModel = SecondOpinionApp().viewModel
    
    @State private var forceUpdate = false
    
    @State private var isOpenAILoading = false
    @State private var isLLAMALoading = false
    
    //TODO: fix it to query properly
    @State private var messageText: String = ""
    @State private var messages: [ChatMessageModelData] = []
    
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var isLoading = false
    
    @State private var searchText = ""
    
    @FocusState private var focuseField: Bool
    
    private func setViewModel() {
        guard let user = users.first else { return }
        viewModel.user = user
        viewModel.historyMessages = historyMessages
        viewModel.onSaveMessage = { (text, isUser) in
            MessageHelper(user: user, modelContext: viewContext).saveMessage(text, isUser: isUser)
        }
    }
    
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
                        setViewModel()
                    }
                    .onChange(of: healthKitManager.isDataFetched) {
                        guard let user = users.first else { return }
                        
                        let totalNumberOfAlcoholicBeverages = healthKitManager.numberOfAlcoholicBeveragesSamples.reduce(0.0) { (result, sample) in
                            result + sample.numberOfAlcoholicBeverages
                        }
                        let totalNumberOfActivityBeverages = healthKitManager.stepCountSamples.reduce(0.0) { (result, sample) in
                            result + sample.stepCount
                        }
                        let medicalConditions = healthKitManager.medicalConditions.map { $0.condition }.joined(separator: ", ")
                        let medications = healthKitManager.medications.map { $0.medication }.joined(separator: ", ")
                        let allergies = healthKitManager.allergies.map { $0.allergy }.joined(separator: ", ")
                        
                        let alcoholType = AlcoholConsumptionTypes.getTypeByValue(totalNumberOfAlcoholicBeverages)
                        let activityType = ActivityLevelTypes.getTypeByValue(totalNumberOfActivityBeverages)
                        
                        user.update(
                            alcohol: user.alcohol == "" ? alcoholType.rawValue : user.alcohol,
                            activity: user.activity == "" ? activityType.rawValue : user.activity,
                            height: user.height == "" ? String(healthKitManager.height) : user.height,
                            weight: user.weight == "" ? String(healthKitManager.weight) : user.weight,
                            medicalConditions: user.medicalConditions == "" ? medicalConditions : user.medicalConditions,
                            medications: user.medications == "" ? medications : user.medications,
                            allergies: user.allergies == "" ? allergies : user.allergies
                        )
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
                                viewModel.showCallpage = true
                            } label: {
                                Image("phone")
                            }
                        }
                    }
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .automatic))
            .padding(.top, viewModel.isPlaying ? 73 : 0)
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
                                            .background(Color(hex: "EBF5FF"))
                                            .cornerRadius(16)
                                            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                            .contextMenu {
                                                MessageContextMenu(
                                                    onCopy: {
                                                        UIPasteboard.general.setValue(
                                                            message.text,
                                                            forPasteboardType: UTType.plainText.identifier
                                                        )
                                                    },
                                                    onSave: {
                                                        message.isBookmarked.toggle()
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
                                        MessageStatusBar(message: message)
                                    }
                                    .padding(.leading, 60)
                                    .padding(.top, 8)
                                } else {
                                    HStack(alignment: .top) {
                                        VStack(alignment: .trailing) {
                                            if messages.last == message && isLoading {
                                                ProgressView()
                                            }
                                            HighlightedText(message: message.text, searchText: searchText)
                                                .padding(.vertical, 2)
                                                .padding(.horizontal, 12)
                                                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                                .contextMenu {
                                                    MessageContextMenu(
                                                        onCopy: {
                                                            UIPasteboard.general.setValue(
                                                                message.text,
                                                                forPasteboardType: UTType.plainText.identifier
                                                            )
                                                        },
                                                        onSave: {
                                                            withAnimation(.easeInOut(duration: 0.3)) {
                                                                message.isBookmarked.toggle()
                                                            }
                                                        },
                                                        onLike: {
                                                            withAnimation(.easeInOut(duration: 0.3)) {
                                                                message.likeStatus = message.likeStatus == .like ? nil : .like
                                                            }
                                                        },
                                                        onDislike: {
                                                            withAnimation(.easeInOut(duration: 0.3)) {
                                                                message.likeStatus = message.likeStatus == .dislike ? nil : .dislike
                                                            }
                                                        }
                                                    )
                                                }
                                            MessageStatusBar(message: message)
                                            
                                        }
                                        .frame(minWidth: 50, minHeight: 50)
                                    }
                                    .padding(.top, 8)
                                }
                            }
                            .id(message.id) //Important for scroll
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .defaultScrollAnchor(.bottom)
                .onTapGesture {
                    self.hideKeyboard()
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
                    scrollToBottom(scrollViewProxy)
                }
                .onChange(of: viewModel.newMessage) {
                    guard let newMessage = viewModel.newMessage else { return }
                    messages.append(newMessage)
                    scrollToBottom(scrollViewProxy)
                    print("HASLO: \(newMessage)")
                }
            }
            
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
                    .focused($focuseField, equals: true)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now()) {
                            self.focuseField = true
                        }
                    }
                // Conditionally show the button if messageText is not empty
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
        let userId = users.first?.id
        let fetchDescriptor = FetchDescriptor<ChatMessageModelData>(sortBy: [SortDescriptor(\ChatMessageModelData.createdAt)])
        do {
            let savedMessages = try viewContext.fetch(fetchDescriptor)
            if savedMessages.isEmpty {
                let chat = ChatModelData(userId: userId, topic: userId!.uuidString)
                let startMessage = ChatMessageModelData(chatId: chat.id, text: "Hello, welcome to 2ndOpinion. My name is Dr.AI. Please, remember that I am not a real doctor and my assessment is not a medical diagnosis. If you’re experiencing serious symptoms, please contact emergency services. How may I help you today?", isUser: false)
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
        let historyMessages = Array(messages.suffix(30))
        let message = ChatMessageModelData(chatId: user.chats?.first?.id, text: messageText, isUser: true)
        messages.append(message)
        saveMessageLocal(message)
        
        //Adding new doctor's message
        let responseMessage = ChatMessageModelData(chatId: user.chats?.first?.id, text: "", isUser: false)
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
