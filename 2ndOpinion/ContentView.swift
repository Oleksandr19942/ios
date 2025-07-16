//
//  ContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import Amplify

struct ContentView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    
    @State private var isUserProfileComplete: Bool = false
    @State private var isLoading: Bool = true
    
    var body: some View {
        ZStack {
            Group {
                if isLoading {
                    CustomProgressView()
                        .scaleEffect(2)
                        .padding(20)
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(10)
                } else {
                    if isUserProfileComplete {
                        ChatView()
                    } else {
                        LoginView()
                    }
                }
            }
            .onAppear {
                Task {
                    await loadUserProfile()
                    if let user = userViewModel.user {
                        await medicalRecordsViewModel.searchMedicalRecords(userId: user.id)
                        await medicationInfoViewModel.fetchMedications(userId: user.id)
                    }
                }
            }
            .overlay {
                if !networkMonitor.isConnected {
                    NetworkErrorLabel()
                }
            }
        }
    }
    
    private func loadUserProfile() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            if let userId = UserDefaults.standard.string(forKey: "activeUserID") {
                await userViewModel.fetchUserByID(userId)
                isUserProfileComplete = (userViewModel.user != nil)
            } else {
                guard let userId = await AuthManager().getSignedUserIdIfExist() else {
                    navigateToLogin()
                    return
                }
                await userViewModel.fetchUserByID(userId)
                isUserProfileComplete = (userViewModel.user != nil)
            }
            if !isUserProfileComplete {
                navigateToLogin()
            }
        } catch {
            print("Error loading user profile: \(error.localizedDescription)")
            navigateToLogin()
        }
    }
    
    private func navigateToLogin() {
        isUserProfileComplete = false
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .modelContainer(UserDataModelContainer(inMemory: true).container)
    }
}
