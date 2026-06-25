//
//  UserViewModel+SwitchAccount.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 14.11.2024.
//

import Amplify
import Foundation
import FirebaseCrashlytics

@MainActor
extension UserViewModel {
    func switchAccount(selectedAccount: User) {
        Task {
            await switchAccountAsync(selectedAccount: selectedAccount)
        }
    }

    func switchAccountAsync(selectedAccount: User) async {
        await MediaImagePipeline.shared.clearAllCaches()

        self.activeAccount = selectedAccount
        self.errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await Amplify.API.query(request: .get(User.self, byId: selectedAccount.id))
            switch result {
            case .success(let user):
                if let user = user {
                    self.activeAccount = user
                    self.user = UserDataModel(user: user)
                    saveActiveAccountToStorage(userID: user.id)
                    await syncDeviceTimezoneIfNeeded()
                    chatViewModel.stopListening()
                    await loadAssociatedAccountsAndChat()
                    chatViewModel.startListening()
                    startUserSubscription(for: user.id)
                } else {
                    self.errorMessage = "User data not found."
                }
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in switchAccountAsync: \(error.localizedDescription)")
                self.errorMessage = "Failed to load data for the selected account."
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("APIError in switchAccountAsync: \(error.localizedDescription)")
            self.errorMessage = "API error: \(error.localizedDescription)"
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in switchAccountAsync: \(error.localizedDescription)")
            self.errorMessage = "Unexpected error occurred."
        }
    }

    func addAssociatedAccount(account: User) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        do {
            var accountToCreate = account
            if accountToCreate.timezone?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false {
                accountToCreate.timezone = DeviceTimezone.ianaIdentifier
            }

            let result = try await Amplify.API.mutate(request: .create(accountToCreate))
            switch result {
            case .success(let user):
                Crashlytics.crashlytics().log("addAssociatedAccount: created user \(user.id)")
                self.associatedAccounts.append(user)
                self.activeAccount = user
                return true
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in addAssociatedAccount: \(error.localizedDescription)")
                self.errorMessage = "Failed to create user: \(error)"
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("API error in addAssociatedAccount: \(error.localizedDescription)")
            self.errorMessage = "Failed to create user: \(error)"
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in addAssociatedAccount: \(error.localizedDescription)")
            self.errorMessage = "Unexpected error occurred."
        }

        return false
    }
    
    func fetchAssociatedAccounts() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        do {
            let result = try await Amplify.API.query(request: .list(User.self))
            switch result {
            case .success(let users):
                if users.isEmpty {
                    self.errorMessage = "No associated accounts found."
                } else {
                    self.associatedAccounts = Array(users)
                    if activeAccount == nil {
                        if let savedUserID = loadActiveAccountFromStorage(),
                           let savedAccount = self.associatedAccounts.first(where: { $0.id == savedUserID }) {
                            activeAccount = savedAccount
                            self.user = UserDataModel(user: savedAccount)
                        } else {
                            activeAccount = sortedAssociatedAccounts.first
                        }
                    }
                }
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in fetchAssociatedAccounts: \(error.localizedDescription)")
                self.errorMessage = "Failed to fetch accounts: \(error)"
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("APIError in fetchAssociatedAccounts: \(error.localizedDescription)")
            self.errorMessage = "Failed to fetch accounts: \(error)"
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchAssociatedAccounts: \(error.localizedDescription)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }
    }

    
    func updateAssociatedAccount() async {
        
    }
    
    func removeAssociatedAccount() async {
        
    }
}
