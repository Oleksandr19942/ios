//
//  UserViewModel+UserOperations.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.08.2025.
//

import Amplify
import Foundation

@MainActor
extension UserViewModel {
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
}
