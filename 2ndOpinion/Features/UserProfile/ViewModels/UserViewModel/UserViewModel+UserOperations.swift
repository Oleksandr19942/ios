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
        defer { isLoading = false }
        errorMessage = nil
        do {
            self.user = try await userRepository.fetchUserByID(userID)
        } catch {
            self.errorMessage = "Failed to fetch user: \(error)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in fetchUserByID: \(error.localizedDescription)")
        }
    }
    
    func deleteMainUser() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        let mutation = """
        mutation RemoveAccount {
          removeAccount
        }
        """
        let request = GraphQLRequest<String>(
            document: mutation,
            responseType: String.self,
            decodePath: "removeAccount"
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                Crashlytics.crashlytics().log("deleteMainUser: success — \(response)")
                await MediaImagePipeline.shared.clearAllCaches()
                await authManager.signOut {}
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
    }

    func deleteChildUser(user: User) async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        
        do {
            let request = GraphQLRequest<User>.delete(user)
            let result = try await Amplify.API.mutate(request: request)
            
            switch result {
            case .success(let deletedUser):
                Crashlytics.crashlytics().log("deleteChildUser: success — \(deletedUser.id)")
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
    
    func updateUser(user: UserDataModel, showsLoadingIndicator: Bool = true) async {
        guard self.user != nil else { return }
        if showsLoadingIndicator {
            isLoading = true
        }
        defer {
            if showsLoadingIndicator {
                isLoading = false
            }
        }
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
    }

    /// Keeps Amplify `User` caches aligned with freshly updated profile data.
    /// This ensures views reading `activeAccount` / `associatedAccounts` show
    /// current names immediately after profile save.
    func syncAmplifyUserCaches(with updatedUserData: UserDataModel) {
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
