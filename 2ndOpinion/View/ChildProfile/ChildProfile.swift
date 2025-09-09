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
    @State private var actions = ["Male".localized, "Female".localized, "Prefer not to say".localized]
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
                Button("cancel".localized) {
                    presentationMode.wrappedValue.dismiss()
                }
                .padding(.leading)
                .padding(.top)
                .foregroundColor(Color(hex: "#2B99D2"))
                Spacer()
            }
            if !isKeyboardVisible {
            Image(.childProfile)
                .frame(width: 300, height: 150)
                .padding(.top, 8)
            
            Text("child_age_limit_description".localized)
                .customFont(style: TypographyStyle.bodyMRegular)
                .foregroundColor(.grey153)
                .lineLimit(3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            }
            Form {
                Section {
                    HStack {
                        ZStack(alignment: .leading) {
                            if firstName.isEmpty {
                                Text("child_first_name".localized)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                            }
                            TextField("", text: $firstName)
                                .foregroundColor(.black)
                        }
                    }
                    HStack {
                        ZStack(alignment: .leading) {
                            if lastName.isEmpty {
                                Text("child_last_name".localized)
                                    .customFont(style: TypographyStyle.bodyLRegular)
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
                        Text("gender".localized)
                            .customFont(style: TypographyStyle.bodyLRegular)
                        Spacer()
                        Text(gender.isEmpty ? "" : gender)
                            .customFont(style: TypographyStyle.bodyLRegular)
                            .foregroundColor(.gray)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectGender = true
                    }
                    .actionSheet(isPresented: $selectGender) {
                        ActionSheet(
                            title: Text("gender".localized),
                            message: Text("gender_description".localized),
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
                        birthday: birthday,
                        accountType: .child
                    )
                    let isSuccess = await userViewModel.addAssociatedAccount(account: newAccount)
                    if isSuccess, let createdUserID = userViewModel.activeAccount?.id {
                        await chatViewModel.createChat(for: createdUserID)
                        if let newChat = chatViewModel.chat, newChat.userId == createdUserID {
                            userViewModel.switchAccount(selectedAccount: newAccount)
                            await userViewModel.fetchUserByID(createdUserID)
                            await MainActor.run {
                                showChatScreen = true
                                chatViewModel.clearChatData()
                            }
                        } else {
                            print("Failed to associate chat. Chat: \(String(describing: chatViewModel.chat)), Expected userID: \(createdUserID)")
                        }
                    } else {
                        print("Failed to add associated account")
                    }
                }
            }) {
                Text("save".localized)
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

