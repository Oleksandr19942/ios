//
//  ChildProfile.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 02.12.2024.
//

import SwiftUI

struct ChildProfile: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.presentationMode) var presentationMode
    
    @State private var isHealthDataAuthorized = false
    @State private var selectGender = false
    @State private var actions = ["Male", "Female", "Prefer not to say"]
    @State private var showChatScreen = false
    
    @State private var isBirthdayPickerVisible: Bool = false
    @State private var isKeyboardVisible = false
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var gender: String = ""
    @State private var birthday: String?
    
    var isFormValid: Bool {
        !firstName.isEmpty && !lastName.isEmpty && !gender.isEmpty && birthday != nil
    }
    
    var body: some View {
        VStack {
            HStack {
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .padding(.leading)
                .padding(.top)
                .foregroundColor(Color(hex: "#2B99D2"))
                Spacer()
            }
            if !isKeyboardVisible {
            Image(.childProfile)
                .frame(width: 300, height: 200)
                .padding(.top, 24)
            
            Text(Constants.childAgeLimit)
                .font(.system(size: 16, weight: .regular))
                .lineLimit(3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            }
            Form {
                Section {
                    HStack {
                        ZStack(alignment: .leading) {
                            if firstName.isEmpty {
                                Text("Child’s First Name")
                                    .foregroundColor(.black)
                                    .fontWeight(.light)
                            }
                            TextField("", text: $firstName)
                                .foregroundColor(.black)
                        }
                    }
                    HStack {
                        ZStack(alignment: .leading) {
                            if lastName.isEmpty {
                                Text("Child’s Last Name")
                                    .foregroundColor(.black)
                                    .fontWeight(.light)
                            }
                            TextField("", text: $lastName)
                                .foregroundColor(.black)
                        }
                    }
                    VStack {
                        BirthdayPickerView(
                            birthday: $birthday,
                            isPickerVisible: $isBirthdayPickerVisible,
                            healthKitDateOfBirth: healthKitManager.dateOfBirth,
                            isHealthDataAuthorized: isHealthDataAuthorized,
                            isSpecialCase: true
                        )
                    }
                    HStack {
                        Text("Gender")
                        Spacer()
                        Text(gender.isEmpty ? "" : gender)
                            .foregroundColor(.gray)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectGender = true
                    }
                    .actionSheet(isPresented: $selectGender) {
                        ActionSheet(
                            title: Text("Gender"),
                            message: Text("Select your gender assigned at birth."),
                            buttons: actionSheetButtons()
                        )
                    }
                }
                .listRowBackground(Color("grey242"))
            }
            .background(Color.clear)
            .scrollContentBackground(.hidden)
            
            Button(action: {
                Task {
                    let newAccount = User(
                        firstName: firstName,
                        lastName: lastName,
                        gender: gender,
                        birthday: birthday
                    )
                    let isSuccess = await userViewModel.addAssociatedAccount(account: newAccount)
                    if isSuccess, let createdUserID = userViewModel.activeAccount?.id {
                        await chatViewModel.createChat(for: createdUserID)
                        if let newChat = chatViewModel.chat, newChat.userId == createdUserID {
                            userViewModel.switchAccount(selectedAccount: newAccount)
                            
                            Task {
                                if let userID = userViewModel.activeAccount?.id {
                                    try await userViewModel.fetchUserByID(userID)
                                    await MainActor.run {
                                        showChatScreen = true
                                    }
                                }
                            }
                            chatViewModel.clearChatData()
                            await MainActor.run {
                                showChatScreen = true
                            }
                        } else {
                            print("Failed to associate chat with the new user")
                        }
                    }
                }
            }) {
                Text("Continue")
                    .fontWeight(.semibold)
                    .frame(height: 48)
                    .frame(maxWidth: .infinity)
                    .background(isFormValid ? Color(.blue43) : Color("grey242"))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 26)
            }
            .disabled(!isFormValid)
            .fullScreenCover(isPresented: $showChatScreen) {
                ChatView()
            }
        }
        .onAppear {
            addKeyboardObservers()
        }
        .onDisappear {
            removeKeyboardObservers()
        }
        .overlay {
            if !networkMonitor.isConnected {
                NetworkErrorLabel()
            }
        }
    }
    
    private func actionSheetButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = actions.map { text in
                .default(Text(text), action: {
                    gender = text
                })
        }
        buttons.append(.cancel())
        return buttons
    }
    
    private func addKeyboardObservers() {
        NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { _ in
            withAnimation {
                isKeyboardVisible = true
            }
        }
        NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
            withAnimation {
                isKeyboardVisible = false
            }
        }
    }
    
    private func removeKeyboardObservers() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
}

