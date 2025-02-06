//
//  MessageInputView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 06.02.2025.
//

import SwiftUI

struct MessageInputView: View {
    @Binding var messageText: String
    @Binding var showOptions: Bool
    var isFocused: FocusState<Bool>.Binding
    let isSearchActive: Bool
    let isAnimating: Bool
    let sendMessage: () async -> Void
    
    var body: some View {
        HStack {
            Button {
                withAnimation(.spring()) {
                    showOptions.toggle()
                }
            } label: {
                Image(showOptions ? .icAddFiles : .icAddFile)
            }
            
            TextField("Message", text: $messageText, axis: .vertical)
                .textFieldStyle(PlainTextFieldStyle())
                .padding(.horizontal)
                .padding(.vertical, messageText.count > 30 ? 8 : 0)
                .frame(minHeight: 40)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(.grey242), lineWidth: 1)
                )
                .lineLimit(1...10)
                .focused(isFocused)
                .disabled(isSearchActive)
            
            if !messageText.isEmpty {
                Button {
                    Task {
                        await sendMessage()
                    }
                } label: {
                    Image("send")
                }
                .disabled(isAnimating)
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.3), value: messageText.isEmpty)
            }
        }
        .padding(.bottom, 16)
        .padding(.horizontal, 20)
    }
}

