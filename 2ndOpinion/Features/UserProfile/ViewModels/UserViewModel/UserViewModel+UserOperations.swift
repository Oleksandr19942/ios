//
//  UserViewModel+UserOperations.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.08.2025.
//

import Amplify
import Foundation
import FirebaseCrashlytics

@MainActor
extension UserViewModel {
    func fetchUserByID(_ userID: String) async {
        isLoading = true
        errorMessage = nil
        do {
            self.user = try await userRepository.fetchUserByID(userID)
        } catch {
            self.errorMessage = "Failed to fetch user: \(error)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in fetchUserByID: \(error.localizedDescription)")
        }
        isLoading = false
    }
    
    func deleteMainUser() async {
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
                await MediaImagePipeline.shared.clearAllCaches()
                await AuthService().signOut {
                    print("SignOut completed after deletion")
                }
            case .failure(let apiError):
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("GraphQL error in deleteMainUser: \(apiError.localizedDescription)")
                self.errorMessage = "Failed to delete user: \(apiError)"
            }
        } catch let apiError as APIError {
            Crashlytics.crashlytics().record(error: apiError)
            Crashlytics.crashlytics().log("APIError in deleteMainUser: \(apiError.localizedDescription)")
            self.errorMessage = "Unable to delete user: \(apiError.errorDescription)"
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in deleteMainUser: \(error.localizedDescription)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }

        isLoading = false
    }
    
    func deleteChildUser(user: User) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let request = GraphQLRequest<User>.delete(user)
            let result = try await Amplify.API.mutate(request: request)
            
            switch result {
            case .success(let deletedUser):
                print("Delete user successful: \(deletedUser)")
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in deleteChildUser: \(error.localizedDescription)")
                self.errorMessage = "Failed to delete user: \(error)"
            }
        } catch let apiError as APIError {
            Crashlytics.crashlytics().record(error: apiError)
            Crashlytics.crashlytics().log("APIError in deleteChildUser: \(apiError.localizedDescription)")
            self.errorMessage = "Unable to delete user: \(apiError.errorDescription)"
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in deleteChildUser: \(error.localizedDescription)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }
        isLoading = false
    }
        
    func profile() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let users = try await userRepository.fetchUsers()
            if let mainUser = users.first(where: { $0.accountType == .main }) {
                self.user = mainUser
            }
            self.openUserProfile = false
        } catch {
            self.errorMessage = "Failed to fetch user: \(error)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in profile(): \(error.localizedDescription)")
        }
    }
    
    func updateUser(user: UserDataModel) async {
        guard let _ = self.user else { return }
        isLoading = true
        errorMessage = nil

        do {
            let updatedUserData = try await userRepository.updateUser(user)
            self.user = updatedUserData
            syncAmplifyUserCaches(with: updatedUserData)
        } catch {
            self.errorMessage = "Failed to update user: \(error)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in updateUser(): \(error.localizedDescription)")
        }
        isLoading = false
    }

    /// Keeps Amplify `User` caches aligned with freshly updated profile data.
    /// This ensures views reading `activeAccount` / `associatedAccounts` show
    /// current names immediately after profile save.
    private func syncAmplifyUserCaches(with updatedUserData: UserDataModel) {
        let amplifyUser = updatedUserData.toAmplifyUser()

        if activeAccount?.id == amplifyUser.id {
            activeAccount = amplifyUser
        }

        if let index = associatedAccounts.firstIndex(where: { $0.id == amplifyUser.id }) {
            associatedAccounts[index] = amplifyUser
        }
    }

    enum UserProfileMetric {
        case height
        case weight
    }

    func saveMetricAndSync(_ metric: UserProfileMetric) async {
        guard var updatedUser = user else { return }
        switch metric {
        case .height:
            if let currentHeight = updatedUser.height {
                updatedUser.height = currentHeight.replacingOccurrences(of: ",", with: ".")
            }
        case .weight:
            if let currentWeight = updatedUser.weight {
                updatedUser.weight = currentWeight.replacingOccurrences(of: ",", with: ".")
            }
        }
        await updateUser(user: updatedUser)
    }

    func revertMetric(_ metric: UserProfileMetric?, heightSnapshot: String, weightSnapshot: String) {
        guard let currentUser = user else { return }
        switch metric {
        case .height:
            currentUser.height = heightSnapshot
        case .weight:
            currentUser.weight = weightSnapshot
        case .none:
            break
        }
    }
}
