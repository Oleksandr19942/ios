//
//  ContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var viewContext
    @EnvironmentObject var userViewModel: UserViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    @EnvironmentObject var sceneDelegate: SceneDelegate
    
    @State private var isUserProfileComplete: Bool = false
    
    var body: some View {
        Group {
            if isUserProfileComplete {
                ChatView()
            } else {
                LoginView()
            }
        }
        .onAppear {
            Task {
                await userViewModel.profile()
                checkUserProfile()
            }
        }
        .overlay {
            if !networkMonitor.isConnected {
                NetworkErrorLabel()
            }
        }
    }
    
    private func checkUserProfile() {
        guard let user = userViewModel.user else {
            print("No current user found")
            isUserProfileComplete = false
            return
        }
        isUserProfileComplete = true
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().modelContainer(PreviewModelContainer.shared)
    }
}
