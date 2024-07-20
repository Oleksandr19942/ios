//
//  AWSAuthManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 17.06.2024.
//

import Foundation
import Amplify
import AWSCognitoAuthPlugin
import AWSMobileClient
import SwiftUI
import AWSGoogleSignIn
import AWSAPIPlugin

enum AuthType: String {
    case google = "Google"
    case apple = "SignInWithApple"
}

class AWSInitializer {
    static let shared = AWSInitializer()
    
    func configureAmplfy() {
        do {
            try Amplify.add(plugin: AWSCognitoAuthPlugin())
            try Amplify.add(plugin: AWSAPIPlugin())
            try Amplify.configure(with: .amplifyOutputs)
            print("Initialized Amplify")
        } catch {
            print("Unable to configure Amplify \(error)")
        }
    }
    
    func initializeAWSMobileClient() {
        AWSMobileClient.default().initialize { (userState, error) in
            if let error = error {
                print("Error initializing AWSMobileClient: \(error.localizedDescription)")
            } else if let userState = userState {
                print("AWSMobileClient initialized. Current UserState: \(userState.rawValue)")
            }
        }
    }
}

struct AuthManager: UIViewControllerRepresentable {
    
    let navController =  UINavigationController()
    
    let openIDScope = "openid"
    let emailScope = "email"
    let profileScope = "profile"
    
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
        var parent: AuthManager
        
        init(_ authManager: AuthManager) {
            self.parent = authManager
        }
    }
}

extension AuthManager {
    
    func signInWith(_ type: AuthType, completionHandler: @escaping (User) -> Void) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return
        }
        
        let hostedUIOptions = HostedUIOptions(scopes: [openIDScope, emailScope, profileScope], identityProvider: type.rawValue)

        AWSMobileClient.default().showSignIn(presentationAnchor: window, hostedUIOptions: hostedUIOptions) { (userState, error) in
            if let error = error {
                print(error.localizedDescription)
            }
            if let userState = userState {
                print("Status: \(userState.rawValue)")
                
                AWSMobileClient.default().getTokens { (tokens, error) in
                    if let error = error {
                        print("error \(error)")
                    } else if let tokens = tokens {
                        let claims = tokens.idToken?.claims
                        let name = claims?["name"] as? String ?? ""
                        let email = claims?["email"] as? String ?? ""
                        
                        let separatedNames = name.components(separatedBy: " ")
                        let user = User(
                            firstName: separatedNames[0],
                            lastName: separatedNames[1],
                            email: email
                        )
                        completionHandler(user)
                    }
                }
            }
        }
    }
    
    func signOut() {
        AWSMobileClient.default().signOut()
    }
    
    func isUserSignedIn() -> Bool {
        AWSMobileClient.default().currentUserState == .signedIn
    }
}
