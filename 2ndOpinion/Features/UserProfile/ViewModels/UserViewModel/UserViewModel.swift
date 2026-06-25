//
//  UserViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.10.2024.
//

import Amplify
import SwiftUI
import Combine
import FirebaseCrashlytics

enum AddChildAction {
    case showChildProfile
    case showSubscriptionSheet
    case disableButton
}

extension User: Identifiable {
    
}

@MainActor
final class UserViewModel: ObservableObject {
    @Published var user: UserDataModel?
    @Published var activeAccount: User?
    @Published var associatedAccounts: [User] = []
    @Published var appleHealth: AppleHealth?
    @Published var isProfileLoading: Bool = true
    @Published var isProfileComplete: Bool = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var navigateToLoginView = false
    
    @Published var firstName: String = ""
    @Published var middleName: String = ""
    @Published var lastName: String = ""
    @Published var birthday: String?
    @Published var showAlert: Bool = false
    @Published var openUserProfile = false
    @Published var showChatScreen = false
    @Published var hasCompletedOnboarding: Bool = false
    @Published var lastOnboardingStep: OnboardingStep? = .login
    @Published var openLogIn: Bool = false
        
    private var tempFirstName: String = ""
    private var tempMiddleName: String = ""
    private var tempLastName: String = ""
    let activeUserKey = "activeUserID"
    let userRepository: UserRepository
    let chatViewModel: ChatViewModel
    let authManager: AuthService
    let networkMonitor: NetworkMonitor
    private     let subscriptionManager = UserSubscriptionService()
    private weak var navigationManager: NavigationService?
    
    var locationString: String? {
        let parts = [user?.location?.country, user?.location?.city].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    init(
        userRepository: UserRepository,
        chatViewModel: ChatViewModel,
        networkMonitor: NetworkMonitor,
        navigationManager: NavigationService? = nil,
        authManager: AuthService = AuthService()
    ) {
        self.userRepository = userRepository
        self.chatViewModel = chatViewModel
        self.networkMonitor = networkMonitor
        self.navigationManager = navigationManager
        self.authManager = authManager
        
        subscriptionManager.onUserUpdate = { [weak self] updatedUser in
            guard let self = self else { return }
            let incoming = UserDataModel(user: updatedUser)
            guard let currentUser = self.user, currentUser.id == incoming.id else { return }

            if let incomingDate = incoming.updatedAt,
               let currentDate = currentUser.updatedAt {
                if incomingDate > currentDate {
                    self.user = incoming
                }
            } else {
                self.user = incoming
            }
        }
    }
    
    func startUserSubscription(for userID: String) {
        subscriptionManager.startListening(userID: userID)
    }

    func stopUserSubscription() {
        subscriptionManager.stopListening()
    }
    
    func childAccountsCount() -> Int {
        sortedAssociatedAccounts.filter { $0.accountType == .child }.count
    }
    
    func handleAddChildButton(subscriptionViewModel: SubscriptionViewModel) -> AddChildAction {
        let childCount = childAccountsCount()
        if subscriptionViewModel.isPremiumUser {
            if childCount < 5 {
                return .showChildProfile
            } else {
                return .disableButton
            }
        } else {
            if childCount < 1 {
                return .showChildProfile
            } else {
                return .showSubscriptionSheet
            }
        }
    }
    
    func canAddMoreChildren(subscriptionViewModel: SubscriptionViewModel) -> Bool {
        handleAddChildButton(subscriptionViewModel: subscriptionViewModel) != .disableButton
    }

    func addChildButtonText(subscriptionViewModel: SubscriptionViewModel) -> String {
        switch handleAddChildButton(subscriptionViewModel: subscriptionViewModel) {
        case .showChildProfile:
            return "AddChildAccount".localized
        case .showSubscriptionSheet, .disableButton:
            return "MaxChildrenLimit".localized
        }
    }
    
    var sortedAssociatedAccounts: [User] {
        associatedAccounts.sorted { first, second in
            if first.accountType == .main { return true }
            if second.accountType == .main { return false }
            return (first.createdAt ?? Temporal.DateTime.now()) < (second.createdAt ?? Temporal.DateTime.now())
        }
    }
    
    private func normalizedLanguage(_ lang: String) -> String {
        LanguageService.shared.backendLanguageValue(lang)
    }
    
    func updateLanguage(_ newLanguage: String) async {
        let lang = normalizedLanguage(newLanguage)
        self.user?.language = lang
        await sendLanguageToBackend()
    }
    
    private func sendLanguageToBackend() async {
        guard let currentUser = self.user else { return }
        currentUser.language = normalizedLanguage(LanguageService.shared.currentLanguage)
        await updateUser(user: currentUser)
    }
    
    func loadUserProfile(
        userId: String,
        skipOnboardingCheck: Bool = false
    ) async {
        isProfileLoading = true
        defer { isProfileLoading = false }
        
        await fetchUserByID(userId)

        guard let loadedUser = user else {
            Crashlytics.crashlytics().log("loadUserProfile: user not found for id \(userId)")
            isProfileComplete = false
            hasCompletedOnboarding = false
            lastOnboardingStep = .accountProfile
            return
        }

        if !skipOnboardingCheck,
           let stepRaw = UserDefaults.standard.value(forKey: "onboardingStep") as? Int,
           let savedStep = OnboardingStep(rawValue: stepRaw) {
            isProfileComplete = false
            hasCompletedOnboarding = false
            lastOnboardingStep = savedStep
        } else if loadedUser.isProfileComplete {
            isProfileComplete = true
            hasCompletedOnboarding = true
            lastOnboardingStep = .chat
            UserDefaults.standard.removeObject(forKey: "onboardingStep")
        } else if !skipOnboardingCheck {
            isProfileComplete = false
            hasCompletedOnboarding = false
            lastOnboardingStep = .accountProfile
            UserDefaults.standard.set(
                OnboardingStep.accountProfile.rawValue,
                forKey: "onboardingStep"
            )
        }

        await syncDeviceTimezoneIfNeeded()
    }
    
    func refreshChatData() {
        Task {
            await refreshChatDataIfNeeded()
        }
    }

    func refreshChatDataIfNeeded() async {
        await loadAssociatedAccountsAndChat()
        chatViewModel.startListening()

        if let userID = self.user?.id {
            self.startUserSubscription(for: userID)
        }
    }

    func loadAssociatedAccountsAndChat() async {
        await fetchAssociatedAccounts()
        guard let user = user else { return }
        chatViewModel.loadChatsFromLocal(userId: user.id)
        await chatViewModel.fetchChats(user.id)

        if let navigationManager {
            if await navigationManager.consumePendingChatDeepLink(
                chatViewModel: chatViewModel,
                userId: user.id
            ) {
                // Push deep link chat is active; UI layer switches to the chat tab.
            } else if navigationManager.pendingChatDeepLink == nil {
                await chatViewModel.restoreLastActiveChat()
                if let chat = chatViewModel.chat {
                    if networkMonitor.isConnected {
                        await chatViewModel.resumePendingAssistantReplyIfNeeded(userId: user.id)
                    }
                    chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
                }
            }
        } else {
            await chatViewModel.restoreLastActiveChat()
            if let chat = chatViewModel.chat {
                if networkMonitor.isConnected {
                    await chatViewModel.resumePendingAssistantReplyIfNeeded(userId: user.id)
                }
                chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
            }
        }

        let _ = await chatViewModel.fetchSavedMessages(userID: user.id)
    }
    
    func removeUserAvatar() async {
        guard let currentUser = self.user else { return }

        currentUser.avatar = nil
        await updateUser(user: currentUser)
    }
    
    var hasChanges: Bool {
        firstName != tempFirstName ||
        middleName != tempMiddleName ||
        lastName != tempLastName
    }
    
    var isFormValid: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func loadUserData() {
        if let user = user {
            let first = user.firstName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let middle = user.middleName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let last = user.lastName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            if !first.isEmpty || !middle.isEmpty || !last.isEmpty {
                firstName = first
                middleName = middle
                lastName = last
            } else {
                let names = splitDisplayName(user.displayName ?? "")
                firstName = names.first
                middleName = names.middle
                lastName = names.last
            }

            tempFirstName = firstName
            tempMiddleName = middleName
            tempLastName = lastName
        }
    }
    
    @discardableResult
    func applyNameChangesToUser() -> Bool {
        guard isFormValid, let currentUser = user else {
            showAlert = true
            return false
        }

        let trimmedFirst = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMiddle = middleName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLast = lastName.trimmingCharacters(in: .whitespacesAndNewlines)

        currentUser.firstName = trimmedFirst
        currentUser.middleName = trimmedMiddle
        currentUser.lastName = trimmedLast
        currentUser.displayName = generateDisplayName()

        firstName = trimmedFirst
        middleName = trimmedMiddle
        lastName = trimmedLast
        tempFirstName = trimmedFirst
        tempMiddleName = trimmedMiddle
        tempLastName = trimmedLast

        syncAmplifyUserCaches(with: currentUser)
        return true
    }

    func saveUserInBackground() {
        guard let currentUser = user else { return }
        Task {
            await updateUser(user: currentUser, showsLoadingIndicator: false)
        }
    }

    func saveUser() async {
        guard applyNameChangesToUser() else { return }
        guard let currentUser = user else { return }
        await updateUser(user: currentUser)
    }
    
    func hasUnsavedChanges() -> Bool {
        hasChanges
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
    
    func updateUserProfile(for type: SelectionType, value: String?) async {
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
            updatedUser.language = value.map { LanguageService.shared.backendLanguageValue($0) }
            if let val = value {
                LanguageService.shared.currentLanguage = LanguageService.shared.normalizedLanguageCode(val)
            }
        }

        await updateUser(user: updatedUser)
    }
    
    func saveActiveAccountToStorage(userID: String) {
        UserDefaults.standard.set(userID, forKey: activeUserKey)
    }
    
    func loadActiveAccountFromStorage() -> String? {
        return UserDefaults.standard.string(forKey: activeUserKey)
    }
    
    func clearUserData() {
        user = nil
        activeAccount = nil
        associatedAccounts.removeAll()
        Task {
            await MediaImagePipeline.shared.clearAllCaches()
        }
    }
    
    func clearUserActiveUser() {
        user = nil
        activeAccount = nil
    }

    func clearLastActiveChat() {
        UserDefaults.standard.lastActiveChatId = nil
    }
    
    func validateSessionAndLoadProfile() async {
        let localUserId = await authManager.getSignedUserIdIfExist()
        guard let localId = localUserId else {
            openLogIn = true
            return
        }
        
        guard networkMonitor.isConnected else {
            openLogIn = false
            await loadUserProfile(userId: localId, skipOnboardingCheck: false)
            return
        }
        
        let validatedUserId = await authManager.getValidatedUserIdIfExist()
        
        if let id = validatedUserId {
            openLogIn = false
            await loadUserProfile(
                userId: id,
                skipOnboardingCheck: false
            )
        } else {
            await authManager.signOut {
                Task {
                    await MediaImagePipeline.shared.clearAllCaches()
                }
                self.hasCompletedOnboarding = false
                self.lastOnboardingStep = .login
                UserDefaults.standard.removeObject(forKey: "onboardingStep")
                self.openLogIn = true
            }
        }
    }
    
    var isFormIncomplete: Bool {
        user?.birthday == nil ||
        (user?.gender ?? "").isEmpty ||
        user?.gender?.lowercased() == "not set" ||
        user?.displayName?.isEmpty == true ||
        user?.displayName?.lowercased() == "unknown"
    }
}
