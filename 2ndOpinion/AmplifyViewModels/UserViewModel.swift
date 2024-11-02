//
//  UserViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.10.2024.
//

import Amplify
import SwiftUI

@MainActor
class UserViewModel: ObservableObject {
    @Published var user: User?
    @Published var users: [User] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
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
                self.users.append(user)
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
    
    func fetchUserByID(_ userID: String) async {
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
    }
    
    //TODO: change UserModelData => User (e.g. SwiftData to Amplify models)
    func updateUser(userData: UserModelData) async {
        guard let existingUser = self.user else { return }
        
        var updatedUser = existingUser
        updatedUser.firstName = userData.firstName
        updatedUser.lastName = userData.lastName
        updatedUser.email = userData.email
        updatedUser.gender = userData.gender
        updatedUser.phone = userData.phone
        updatedUser.avatar = userData.avatar
        updatedUser.smoking = userData.smoking
        updatedUser.alcohol = userData.alcohol
        updatedUser.activity = userData.activity
        updatedUser.height = userData.height
        updatedUser.weight = userData.weight
        updatedUser.medicalConditions = userData.medicalConditions
        updatedUser.medications = userData.medications
        updatedUser.allergies = userData.allergies
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .update(updatedUser))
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
}
