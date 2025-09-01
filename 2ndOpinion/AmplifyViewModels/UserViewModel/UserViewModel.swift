//
//  UserViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.10.2024.
//

import Amplify
import SwiftUI
import Combine

extension User: Identifiable {
    
}

@MainActor
class UserViewModel: ObservableObject {
    @Published var user: UserDataModel?
    @Published var activeAccount: User?
    @Published var associatedAccounts: [User] = []
    @Published var appleHealth: AppleHealth?
    @Published var isProfileLoading: Bool = true
    @Published var isProfileComplete: Bool = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var navigateToLoginView = false
    @Published var openUserProfile = false
    
    @Published var firstName: String = ""
    @Published var middleName: String = ""
    @Published var lastName: String = ""
    @Published var birthday: String?
    @Published var height: String = ""
    @Published var weight: String = ""
    @Published var showAlert: Bool = false
        
    var hasLoadedAssociatedData = false
    private var tempFirstName: String = ""
    private var tempMiddleName: String = ""
    private var tempLastName: String = ""
    private let activeUserKey = "activeUserID"
    let userRepository: UserRepository
    let chatViewModel: ChatViewModel
    private let authManager: AuthManager
    private var cancellables = Set<AnyCancellable>()

    init(userRepository: UserRepository, chatViewModel: ChatViewModel, authManager: AuthManager = AuthManager()) {
        self.userRepository = userRepository
        self.chatViewModel = chatViewModel
        self.authManager = authManager
        
        LanguageManager.shared.$currentLanguage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newLang in
                Task { await self?.updateLanguage(newLang) }
            }
            .store(in: &cancellables)
    }
    
    private func normalizedLanguage(_ lang: String) -> String {
        return (lang == "Українська" || lang == "English") ? lang : "English"
    }
    
    func updateLanguage(_ newLanguage: String) async {
        let lang = normalizedLanguage(newLanguage)
        self.user?.language = lang
        await sendLanguageToBackend()
    }
    
    private func sendLanguageToBackend() async {
        guard let currentUser = self.user else { return }
        currentUser.language = normalizedLanguage(LanguageManager.shared.currentLanguage)
        await updateUser(user: currentUser)
    }

    func loadAssociatedAccountsAndChat() async {
        guard !hasLoadedAssociatedData else { return }
        hasLoadedAssociatedData = true
        await fetchAssociatedAccounts()
        if let user = user {
            await chatViewModel.getChatByUserID(user.id)

            if let chat = chatViewModel.chat {
                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
                chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
            }
        }
    }
    
    func loadUserProfile() async {
        isProfileLoading = true
        defer { isProfileLoading = false }

        do {
            if let userId = UserDefaults.standard.string(forKey: "activeUserID") {
                await fetchUserByID(userId)
                isProfileComplete = (user != nil)
            } else {
                guard let userId = await authManager.getSignedUserIdIfExist() else {
                    isProfileComplete = false
                    return
                }
                await fetchUserByID(userId)
                isProfileComplete = (user != nil)
            }
            if !isProfileComplete {
                isProfileComplete = false
            }
            if user != nil {
                      await sendLanguageToBackend()
                  }
        } catch {
            print("Error loading user profile: \(error.localizedDescription)")
            isProfileComplete = false
        }
    }
    
    @MainActor
    func removeUserAvatar() async {
        guard let currentUser = self.user else { return }

        currentUser.avatar = nil
        await updateUser(user: currentUser)
    }
    
    var isFormValid: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func loadUserData() {
        if let user = user {
            let names = splitDisplayName(user.displayName ?? "")
            firstName = names.first
            middleName = names.middle
            lastName = names.last
            tempFirstName = firstName
            tempMiddleName = middleName
            tempLastName = lastName
        }
    }
    
    func saveUser() async {
        guard isFormValid else {
            showAlert = true
            return
        }
        user?.firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        user?.middleName = middleName.trimmingCharacters(in: .whitespacesAndNewlines)
        user?.lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        user?.displayName = generateDisplayName()
        await updateUser(user: user!)
    }
    
    func hasUnsavedChanges() -> Bool {
        firstName != tempFirstName || middleName != tempMiddleName || lastName != tempLastName
    }
    
    func resetToTemporaryValues() {
        firstName = tempFirstName
        middleName = tempMiddleName
        lastName = tempLastName
    }
    
    private func splitDisplayName(_ displayName: String) -> (first: String, middle: String, last: String) {
        let trimmedDisplayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmedDisplayName == "unknown" {
            return ("", "", "")
        }
        let components = displayName.split(separator: " ").map { String($0) }
        let first = components.first ?? ""
        let last = components.last ?? ""
        let middle = components.dropFirst().dropLast().joined(separator: " ")
        return (first, middle, last)
    }
    
    private func generateDisplayName() -> String {
        let components = [
            firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            middleName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        ].filter { !$0.isEmpty }
        return components.joined(separator: " ")
    }
    
    @MainActor
    func updateUserProfile(for type: SelectionType, value: String) async {
        guard let updatedUser = user else { return }

        switch type {
        case .smoking: updatedUser.smoking = value
        case .alcohol: updatedUser.alcohol = value
        case .sleep: updatedUser.sleep = value
        case .activity: updatedUser.activity = value
        case .gender: updatedUser.gender = value
        case .bloodType: updatedUser.bloodType = value
        case .ethnicity: updatedUser.ethnicity = value
        case .conditions: updatedUser.medicalConditions = value
        case .allergies: updatedUser.allergies = value
        case .language:
            updatedUser.language = value
            LanguageManager.shared.currentLanguage = value == "English" ? "en" : "uk"
        }

        await updateUser(user: updatedUser)
    }
    
    func saveActiveAccountToStorage(userID: String) {
        UserDefaults.standard.set(userID, forKey: activeUserKey)
    }
}
