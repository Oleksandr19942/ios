//
//  UserViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.10.2024.
//

import Amplify
import SwiftUI

extension User: Identifiable {
    
}

@MainActor
class UserViewModel: ObservableObject {
    @Published var user: UserDataModel?
    @Published var activeAccount: User?
    @Published var associatedAccounts: [User] = []
    @Published var appleHealth: AppleHealth?
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var navigateToLoginView = false
    @Published var openUserProfile = false
    
    private let userRepository: UserRepository
//    private let chatViewModel: ChatViewModel
//
//    init(userRepository: UserRepository, chatViewModel: ChatViewModel) {
//        self.userRepository = userRepository
//        self.chatViewModel = chatViewModel
//        
//        Task {
//            await loadData()
//        }
//    }
//    
//    func loadData() async {
//        await fetchAssociatedAccounts()
//        if let user = user {
//            await chatViewModel.getChatByUserID(user.id)
//            if let chat = chatViewModel.chat {
//                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
//                chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
//            }
//        }
//    }

     init(userRepository: UserRepository) {
         self.userRepository = userRepository
     }
    
    private let activeUserKey = "activeUserID"
    
    @MainActor
    func removeUserAvatar() async {
        guard var currentUser = self.user else { return }

        currentUser.avatar = nil
        await updateUser(user: currentUser)
    }
    
    func deleteUser() async {
        isLoading = true
        errorMessage = nil

        let customQuery = """
        query DeleteUser {
          deleteUser
        }
        """
        let request = GraphQLRequest<String>(
            document: customQuery,
            responseType: String.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                print("Delete user successful: \(response)")
                await AuthManager().signOut() {
                    self.navigateToLoginView = true
                }
            case .failure(let apiError):
                print("Failed to delete user: \(apiError)")
                self.errorMessage = "Failed to delete user: \(apiError)"
            }
        } catch let apiError as APIError {
            print("API error while deleting user: \(apiError)")
            self.errorMessage = "Unable to delete user: \(apiError.errorDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }

        isLoading = false
    }
        
    func profile() async {
        isLoading = true
        errorMessage = nil
        do {
            let users = try await userRepository.fetchUsers()
            self.user = users.first
        } catch {
            self.errorMessage = "Failed to fetch user: \(error)"
        }
        isLoading = false
    }
    
    func fetchUserByID(_ userID: String) async {
        isLoading = true
        errorMessage = nil
        do {
            self.user = try await userRepository.fetchUserByID(userID)
        } catch {
            self.errorMessage = "Failed to fetch user: \(error)"
        }
        isLoading = false
    }
    
    func updateUser(user: UserDataModel) async {
        guard let existingUser = self.user else { return }
        isLoading = true
        errorMessage = nil
        
        var updatedUser = user
        updatedUser.owner = nil // Remove sensitive data if needed
        
        do {
            let updatedUserData = try await userRepository.updateUser(updatedUser)
            self.user = updatedUserData
        } catch {
            self.errorMessage = "Failed to update user: \(error)"
        }
        isLoading = false
    }
    
    func saveActiveAccountToStorage(userID: String) {
        UserDefaults.standard.set(userID, forKey: activeUserKey)
    }
}

extension UserDataModel {
    var initials: String {
        let first = firstName?.first.map { String($0) } ?? ""
        let last = lastName?.first.map { String($0) } ?? ""
        return (first + last).uppercased()
    }
    
    var displayableName: String {
        if let displayName = displayName?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
           displayName == "unknown" {
            return "Please specify"
        }
        
        if let displayName = displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !displayName.isEmpty {
            return displayName
        }
        
        let fullName = [firstName, middleName, lastName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        
        return fullName.isEmpty ? "Unnamed User" : fullName
    }
}

