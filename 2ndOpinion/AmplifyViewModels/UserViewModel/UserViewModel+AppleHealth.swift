//
//  UserViewModel+AppleHealth.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.11.2024.
//
import Amplify
import Foundation

@MainActor
extension UserViewModel {
    func getAppleHealthByUserID(_ userID: String) async {
        let request = GraphQLRequest<AppleHealth>.list(AppleHealth.self, where: AppleHealth.keys.userId == userID)
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let appleHealthData):
                if !appleHealthData.isEmpty {
                    print("AppleHealth data fetched successfully for userID: \(userID)")
                    self.appleHealth = appleHealthData.first
                } else {
                    print("No AppleHealth data found for userID: \(userID)")
                    self.errorMessage = "No AppleHealth data found."
                }
            case .failure(let error):
                print("Failed to fetch AppleHealth data: \(error)")
                self.errorMessage = "Failed to fetch AppleHealth data: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("Failed to fetch AppleHealth data: \(error)")
            self.errorMessage = "Failed to fetch AppleHealth data: \(error.localizedDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func updateAppleHealth(_ appleHealth: AppleHealth) async {
        isLoading = true
        errorMessage = nil
        //TODO: Check owner for nil in the future
        
        do {
            let result = try await Amplify.API.mutate(request: .update(appleHealth))
            switch result {
            case .success(let updatedAppleHealth):
                print("Successfully updated AppleHealth: \(updatedAppleHealth)")
                self.appleHealth = updatedAppleHealth
            case .failure(let error):
                print("Failed to update AppleHealth: \(error)")
                self.errorMessage = "Failed to update AppleHealth: \(error)"
            }
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
}
