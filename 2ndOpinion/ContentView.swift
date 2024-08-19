//
//  ContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData
//import SwiftUI_NotificationBanner

struct ContentView: View {
    @Environment(\.modelContext) private var viewContext
    @Query private var users: [User]
    
    @EnvironmentObject var sceneDelegate: SceneDelegate
    @EnvironmentObject var notificationHandler:  DYNotificationHandler
    
    @State private var isUserProfileComplete: Bool = false
    
    var body: some View {
        Group {
            if isUserProfileComplete {
                ChatView()
                    .onAppear {
                        guard sceneDelegate.notificationHandler == nil else { return }
                        sceneDelegate.notificationHandler = notificationHandler
                    }
            } else {
                LoginView()
            }
        }
        .onAppear {
            checkUserProfile()
        }
    }
    
    private func checkUserProfile() {
        if let user = users.first, !user.firstName.isEmpty, !user.lastName.isEmpty {
            isUserProfileComplete = true
        } else {
            isUserProfileComplete = false
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().modelContainer(PreviewModelContainer.shared)
    }
}
