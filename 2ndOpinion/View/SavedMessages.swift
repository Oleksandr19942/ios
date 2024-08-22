//
//  SavedMessages.swift
//  2ndOpinion
//
//  Created by Nikandr on 19.07.2024.
//

import SwiftUI
import SwiftData
import Amplify

struct SavedMessages: View {
    @Environment(\.modelContext) private var viewContext
    @Environment(\.dismiss) var dismiss
    @Query private var users: [User]
    
    @ObservedObject var viewModel = _ndOpinionApp().viewModel
    
    //TODO: fix it to query properly
    @State private var messageText: String = ""
    @State private var messages: [SavedMessage] = []
    
    @State private var close: Bool = false
    
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ChatInterface()
                .onAppear() {
                    getSavedMessages()
                }
                .foregroundColor(.black)
                .navigationTitle("Saved Messages")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Color.white, for: .navigationBar)
                .toolbar {
                    
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: { dismiss() }, label: {
                            HStack {
                                Image("arrow_left")
                                Text("Back")
                            }
                        })
                    }
                    
                }
        }
        .searchable(text: $searchText, placement: .automatic)
        .padding(.top, viewModel.isPlaying ? 29 : 0)
    }
    
    var searchResults: [SavedMessage] {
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
            ScrollView {
                VStack {
                    ForEach(searchResults, id: \.self) { message in
                        HStack {
                            if message.isUser {
                                Spacer()
                                HighlightedText(message: message.text, searchText: searchText)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color("grey242"))
                                    .cornerRadius(16)
                            } else {
                                HighlightedText(message: message.text, searchText: searchText)
                                    .padding()
                                    .padding(.vertical, 2)
                                Spacer()
                            }
                        }
                    }
                }
                .padding()
            }
            
            HStack {
                Spacer().frame(width: 20)
                TextField("Write something down", text: $messageText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(.horizontal)
                    .frame(height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color("grey242"), lineWidth: 1)
                    )
                Button {
                    guard !messageText.isEmpty else { return }
                    let message = SavedMessage(text: messageText, isUser: true)
                    saveMyMessage(message)
                    messages.append(message)
                    messageText = ""
                } label: {
                    Image("send")
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 16)
        }
    }
    
    private func saveMyMessage(_ message: SavedMessage) {
        viewContext.insert(message)
        do {
            try viewContext.save()
        } catch {
            fatalError("Faild to save message: \(error)")
        }
    }
    
    private func getSavedMessages() {
        let fetchDescriptor = FetchDescriptor<SavedMessage>(sortBy: [SortDescriptor(\SavedMessage.createdAt)])
        do {
            let savedMessages = try viewContext.fetch(fetchDescriptor)
            savedMessages.forEach { message in
                messages.append(message)
            }
        } catch {
            fatalError("Faild to get messages: \(error)")
        }
    }
}

#Preview {
    SavedMessages()
}
