//
//  LoginView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI
import Amplify
import AWSPluginsCore

struct LoginView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var authType: AuthType = .google
    @State private var isLoading = false
    
    let onFinish: (OnboardingStep) -> Void

    var body: some View {
        ZStack {
            VStack {
                OnboardingHeaderView()
                Spacer()
                VStack {
                    AuthButtonView(
                        imageName: "appleLogo",
                        title: "continue_with_apple",
                        authType: .apple,
                        action: continueWith
                    )

                    Spacer().frame(height: 8)

                    AuthButtonView(
                        imageName: "googleLogo",
                        title: "continue_with_google",
                        authType: .google,
                        action: continueWith
                    )
                }
                Spacer().frame(height: 16)
            }
            .padding(.horizontal)
            .disabled(isLoading)
            
            if isLoading {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
              CustomProgressView()
            }
        }
    }
    
    private func continueWith(_ authType: AuthType) {
        isLoading = true
        
        let completion: (User?) -> Void = { user in
            Task { @MainActor in
                isLoading = false
                guard user != nil else {
                    return
                }
                await userViewModel.profile()
                onFinish(.login)
            }
        }
        
        switch authType {
        case .google:
            AuthService().signInWith(.google, completionHandler: completion)
            print("Login with Google")
        case .apple:
            AuthService().signInWith(.apple, completionHandler: completion)
            print("Login with Apple")
        }
    }
}

#Preview {
    LoginView(onFinish: {_ in })
}
