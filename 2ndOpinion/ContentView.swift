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
    @Environment(NetworkMonitor.self) private var networkMonitor

    var body: some View {
        ZStack {
            Group {
                if userViewModel.isProfileLoading {
                    CustomProgressView()
                        .scaleEffect(2)
                        .padding(20)
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(10)
                } else {
                    if userViewModel.isProfileComplete {
                        ChatView()
                    } else {
                        LoginView()
                    }
                }
            }
            .onAppear {
                Task { await userViewModel.loadUserProfile() }
            }
            .overlay {
                if !networkMonitor.isConnected {
                    NetworkErrorLabel()
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .modelContainer(UserDataModelContainer(inMemory: true).container)
    }
}
