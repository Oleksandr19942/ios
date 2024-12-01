//
//  UserViewModel+SwitchAccount.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 14.11.2024.
//

import Amplify
import Foundation

@MainActor
extension UserViewModel {
    func addAssociatedAccount(account: User) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .create(account))
            switch result {
            case .success(let user):
                print("User created successfully: \(user)")
                self.associatedAccounts.append(user)
                self.activeAccount = user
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
    
    func fetchAssociatedAccounts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: .list(User.self))
            switch result {
            case .success(let users):
                if users.isEmpty {
                    print("No associated accounts found.")
                    self.errorMessage = "No associated accounts found."
                } else {
                    print("Accounts fetched successfully: \(users)")
                    self.associatedAccounts.removeAll()
                    self.associatedAccounts.append(contentsOf: users)
                }
            case .failure(let error):
                print("Failed to fetch accounts: \(error)")
                self.errorMessage = "Failed to fetch accounts: \(error)"
            }
        } catch let error as APIError {
            print("API error while fetching accounts: \(error)")
            self.errorMessage = "Failed to fetch accounts: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }
        
        isLoading = false
    }
    
    func switchAccount(selectedAccount: User) {
        self.activeAccount = selectedAccount
    }
    
    func updateAssociatedAccount() async {
        
    }
    
    func removeAssociatedAccount() async {
        
    }
}
