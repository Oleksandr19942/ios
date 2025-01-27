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
    @Published var user: User?
    @Published var activeAccount: User?
    @Published var associatedAccounts: [User] = []
    @Published var appleHealth: AppleHealth?
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var navigateToLoginView = false
    
    private let activeUserKey = "activeUserID"
    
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
            let result = try await Amplify.API.query(request: .list(User.self))
            switch result {
            case .success(let users):
                if let user = users.first {
                    print("User fetched successfully: \(user)")
                    self.user = user
                } else {
                    print("User not found.")
                    self.errorMessage = "User not found."
                }
            case .failure(let error):
                print("Failed to fetch user: \(error)")
                self.errorMessage = "Failed to fetch user: \(error)"
            }
        } catch let error as APIError {
            print("Failed to fetch user: \(error)")
            self.errorMessage = "Failed to fetch user: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    //TODO: don't use it as for now
    func createUser(user: UserModelData) async {
        let user = User(
            firstName: user.firstName,
            lastName: user.lastName,
            email: user.email,
            gender: user.gender
        )
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .create(user))
            switch result {
            case .success(let user):
                print("User created successfully: \(user)")
                self.user = user
            case .failure(let error):
                print("Failed to create user: \(error)")
                self.errorMessage = "Failed to create user: \(error)"
            }
        } catch let error as APIError {
            print("Failed to create user: \(error)")
            self.errorMessage = "Failed to create user: \(error)"
            
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func fetchUserByID(_ userID: String) async throws {
        let request = GraphQLRequest<User>.get(User.self, byId: userID)
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let user):
                if let user = user {
                    print("User fetched successfully: \(user)")
                    self.user = user
                } else {
                    print("User not found with ID: \(userID)")
                    self.errorMessage = "User not found."
                }
            case .failure(let error):
                print("Failed to fetch user: \(error)")
                self.errorMessage = "Failed to fetch user: \(error)"
            }
        } catch let error as APIError {
            print("Failed to fetch user: \(error)")
            self.errorMessage = "Failed to fetch user: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func updateUser(user: User) async {
        guard let existingUser = self.user else { return }
        
        isLoading = true
        errorMessage = nil
        
        var tempUser = user
        tempUser.owner = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .update(tempUser))
            switch result {
            case .success(let updatedUser):
                print("Successfully updated user: \(updatedUser)")
                self.user = updatedUser
            case .failure(let error):
                print("Failed to update user: \(error)")
                self.errorMessage = "Failed to update user: \(error)"
            }
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func saveActiveAccountToStorage(userID: String) {
        UserDefaults.standard.set(userID, forKey: activeUserKey)
    }
}

public extension User {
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

