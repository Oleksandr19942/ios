//
//  GoogleAuthManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 17.06.2024.
//

import Foundation
import SwiftUI
import AWSMobileClient
import Amplify
import AWSGoogleSignIn
import GoogleSignIn

struct SignInViewController: UIViewControllerRepresentable {
    let navController =  UINavigationController()
    
    func makeUIViewController(context: Context) -> UINavigationController {
        navController.setNavigationBarHidden(true, animated: false)
        let viewController = UIViewController()
        navController.addChild(viewController)
        return navController
    }
    
    func updateUIViewController(_ pageViewController: UINavigationController, context: Context)   { }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }
    
    class Coordinator: NSObject {
        var parent: SignInViewController
        
        init(_ signInViewController: SignInViewController) {
            self.parent = signInViewController
        }
    }
}

extension SignInViewController {
    
    func signInWithGoogle() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            print("Unable to find the window for presentation")
            return
        }
        let hostedUIOptions = HostedUIOptions(scopes: ["openid", "email", "profile"], identityProvider: "Google")

        AWSMobileClient.default().showSignIn(presentationAnchor: window, hostedUIOptions: hostedUIOptions) { (userState, error) in
            if let error = error as? AWSMobileClientError {
                print(error.localizedDescription)
            }
            if let userState = userState {
                print("Status: \(userState.rawValue)")
                
                AWSMobileClient.default().getTokens { (tokens, error) in
                    if let error = error {
                        print("error \(error)")
                    } else if let tokens = tokens {
                        let claims = tokens.idToken?.claims
                        print("username? \(claims?["username"] as? String ?? "No username")")
                        print("cognito:username? \(claims?["cognito:username"] as? String ?? "No cognito:username")")
                        print("email? \(claims?["email"] as? String ?? "No email")")
                        print("name? \(claims?["name"] as? String ?? "No name")")
                        print("picture? \(claims?["picture"] as? String ?? "No picture")")
                    }
                }
            }
            
        }
    }
}
