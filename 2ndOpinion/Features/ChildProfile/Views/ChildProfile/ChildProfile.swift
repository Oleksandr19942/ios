//
//  ChildProfile.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 02.12.2024.
//

import SwiftUI

struct ChildProfile: View {
    @StateObject var healthKitManager = HealthKitService.shared
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var languageManager: LanguageService
    @EnvironmentObject var navigationManager: NavigationService
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectGender = false
    @State private var actions = ["Male".localized, "Female".localized, "Prefer not to say".localized]
    
    @State private var isBirthdayPickerVisible: Bool = false
    @State private var isKeyboardVisible = false
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var middleName: String = ""
    
    @State private var gender: String = ""
    @State private var birthday: String?
    @State private var navigateToEditName = false
    @State private var isLoading = false
    
    var isFormValid: Bool {
        !firstName.isEmpty && !lastName.isEmpty && !gender.isEmpty && birthday != nil
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    HStack {
                        UniversalWidthCircleButton {
                            presentationMode.wrappedValue.dismiss()
                        } content: {
                            Text("cancel".localized)
                                .foregroundColor(Color(hex: "#2B99D2"))
                        }
                        Spacer()
                    }
                    .padding(.leading)
                    .padding(.top)
                    if !isKeyboardVisible {
                        ChildProfileHeaderView()
                    }
                    VStack(spacing: 0) {
                        ProfileChildRow(
                            title: "child_first_name".localized,
                            text: "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
                        )
                        .clipShape(RoundedCorner(radius: 12, corners: [.topLeft, .topRight]))
                        .onTapGesture {
                            navigateToEditName = true
                        }
                        ChildBirthdayPickerView(
                            birthday: $birthday,
                            isPickerVisible: $isBirthdayPickerVisible
                        )
                        .animation(.default, value: isBirthdayPickerVisible)
                        .padding(.horizontal, 16)
                        .background(Color.white)
                        UniversalDivider()
                        
                        HStack {
                            Text("gender".localized)
                                .customFont(style: .bodyLRegular)
                            Spacer()
                            Text(gender.isEmpty ? "Not set".localized : gender)
                                .customFont(style: .bodyLRegular)
                                .foregroundColor(gender.isEmpty ? .gray : Color.black.opacity(0.56))
                            
                            Image(.arrowRightGray)
                                .padding(.leading, 4)
                        }
                        .frame(height: 44)
                        .padding(.horizontal, 16)
                        .background(Color.white)
                        .clipShape(RoundedCorner(radius: 12, corners: [.bottomLeft, .bottomRight]))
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
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.grey242), lineWidth: 1)
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
                Spacer()
                
                Button(action: {
                    isLoading = true
                    Task {
                        let parentLocation = userViewModel.activeAccount?.location ?? Location()
                        let ownerId = await getOwnerId()
                        let newAccount = User(
                            firstName: firstName,
                            lastName: lastName,
                            email: userViewModel.user?.email,
                            gender: gender,
                            birthday: birthday,
                            language: languageManager.backendLanguageValue(languageManager.currentLanguage),
                            accountType: .child,
                            location: parentLocation,
                            owner: ownerId
                        )
                        let isSuccess = await userViewModel.addAssociatedAccount(account: newAccount)
                        if isSuccess, let createdUserID = userViewModel.activeAccount?.id {
                            await chatViewModel.createChat(for: createdUserID)
                            if let newChat = chatViewModel.chat, newChat.userId == createdUserID {
                                userViewModel.switchAccount(selectedAccount: newAccount)
                                await userViewModel.fetchUserByID(createdUserID)
                                await MainActor.run {
                                    navigationManager.showAccountView = false
                                    navigationManager.showChildProfile = false
                                    healthKitManager.reset()
                                    chatViewModel.clearChatData()
                                    chatViewModel.stopListening()
                                    summaryViewModel.stopListening()
                                    userViewModel.stopUserSubscription()
                                }
                            } else {
                                print("Failed to associate chat. Chat: \(String(describing: chatViewModel.chat)), Expected userID: \(createdUserID)")
                            }
                        } else {
                            print("Failed to add associated account")
                        }
                        isLoading = false
                    }
                }) {
                    Text("save".localized)
                        .fontWeight(.semibold)
                        .frame(height: 48)
                        .frame(maxWidth: .infinity)
                        .background(isFormValid ? Color(.blue43) : Color.grey224)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 26)
                }
                .disabled(!isFormValid)
                .fullScreenCover(isPresented: $userViewModel.showChatScreen) {
                    ChatView()
                }
            }
            .overlay {
                if isLoading {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                        CustomProgressView()
                    }
                }
            }
            .background(Color.background)
            .navigationDestination(isPresented: $navigateToEditName) {
                EditNameChildView(
                    firstName: $firstName,
                    middleName: $middleName,
                    lastName: $lastName
                )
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
