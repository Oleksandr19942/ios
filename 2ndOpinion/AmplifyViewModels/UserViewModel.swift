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
    
    func createUser(user: UserModelData) async {
        let user = User(
            firstName: user.firstName,
            lastName: user.lastName,
            email: user.email,
            gender: user.gender
        )
        
        do {
            let result = try await Amplify.API.mutate(request: .create(user))
            switch result {
            case .success(let user):
                    print("User created successfully: \(user)")
            case .failure(let error):
                    print("Failed to create user: \(error)")
            }
        } catch let error as APIError {
            print("Failed to create user: \(error)")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    func fetchUserByID(_ userID: String) async {
        let request = GraphQLRequest<User>.get(User.self, byId: userID)
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let user):
                if let user = user {
                    print("User fetched successfully: \(user)")
                    self.user = user
                } else {
                    print("User not found with ID: \(userID)")
                }
            case .failure(let error):
                print("Failed to fetch user: \(error)")
            }
        } catch let error as APIError {
            print("Failed to fetch user: \(error)")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
    
    func updateUser(user: UserModelData) async {
        let user = User(
            firstName: user.firstName,
            lastName: user.lastName,
            email: user.email,
            gender: user.gender
        )
        
        do {
            let result = try await Amplify.API.mutate(request: .update(user))
            switch result {
            case .success(let user):
                print("Successfully updated user: \(user)")
            case .failure(let error):
                print("Failed to update user: \(error)")
            }
        } catch let error as APIError {
            print("Failed to update user: \(error)")
        } catch {
            print("Unexpected error: \(error)")
        }
    }
}
