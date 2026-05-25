//
//  AWSAuthManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 17.06.2024.
//

import Amplify
import AWSCognitoAuthPlugin
import AWSAPIPlugin
import AWSS3StoragePlugin
import AWSPluginsCore
import FirebaseCrashlytics
import SwiftUI

enum AuthType: String {
    case google = "Google"
    case apple = "SignInWithApple"
}

class AWSInitializer {
    static let shared = AWSInitializer()
    private(set) var isConfigured = false

    func configureAmplfy() {
        guard !isConfigured else { return }
        do {
            try Amplify.add(plugin: AWSCognitoAuthPlugin())
            try Amplify.add(plugin: AWSAPIPlugin(modelRegistration: AmplifyModels()))
            let storagePlugin = AWSS3StoragePlugin()
            try Amplify.add(plugin: storagePlugin)
            #if APP_DEV
            try Amplify.configure(with: .resource(named: "amplify_outputs_dev"))
            #else
            try Amplify.configure(with: .resource(named: "amplify_outputs_prod"))
            #endif
            isConfigured = true
        } catch {
            Crashlytics.crashlytics().record(error: error)
        }
    }
}

struct AuthService: UIViewControllerRepresentable {
    
    let navController = UINavigationController()
    
    func makeUIViewController(context: Context) -> UINavigationController {
        navController.setNavigationBarHidden(true, animated: false)
        let viewController = UIViewController()
        navController.addChild(viewController)
        return navController
    }
    
    func updateUIViewController(_ pageViewController: UINavigationController, context: Context) { }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }
    
    class Coordinator: NSObject {
        var parent: AuthService
        
        init(_ authManager: AuthService) {
            self.parent = authManager
        }
    }
}

extension AuthService {
    
    func signInWith(_ type: AuthProvider, completionHandler: @escaping (User?) -> Void) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return
        }
        
        Task {
            do {
                _ = try await Amplify.Auth.signInWithWebUI(for: type, presentationAnchor: window)
                print("Sign in succeeded")
                fetchUserAttributes(completionHandler: completionHandler)
            }  catch let error as AuthError {
                print("Sign in failed: \(error.localizedDescription)")
                completionHandler(nil)
            } catch {
                print("Unexpected error: \(error)")
                completionHandler(nil)
            }
        }
    }
    
    private func fetchUserAttributes(completionHandler: @escaping (User?) -> Void) {
        Task {
            do {
                let attributes = try await Amplify.Auth.fetchUserAttributes()
                let email = attributes.first(where: { $0.key == .email })?.value ?? ""
                let name = attributes.first(where: { $0.key == .name })?.value ?? ""
                
                let separatedNames = name.components(separatedBy: " ")
                let user = User(
                    firstName: separatedNames.first ?? "",
                    lastName: separatedNames.last ?? "",
                    email: email
                )
                completionHandler(user)
            } catch {
                print("Fetching user attributes failed: \(error.localizedDescription)")
                completionHandler(nil)
            }
        }
    }
    
    func signOut(onComplete: @escaping () -> Void) async {
        let result = await Amplify.Auth.signOut()
        guard let signOutResult = result as? AWSCognitoSignOutResult
        else {
            print("Signout failed")
            return
        }
        switch signOutResult {
        case .complete:
            onComplete()
            print("Signed out successfully")
            
        case let .partial(revokeTokenError, globalSignOutError, hostedUIError):
            
            if let hostedUIError = hostedUIError {
                print("HostedUI error  \(String(describing: hostedUIError))")
            }
            
            if let globalSignOutError = globalSignOutError {
                print("GlobalSignOut error  \(String(describing: globalSignOutError))")
            }
            
            if let revokeTokenError = revokeTokenError {
                print("Revoke token error  \(String(describing: revokeTokenError))")
            }
            
        case .failed(let error):
            print("SignOut failed with \(error)")
        }
    }
    
    func isUserSignedIn() async -> Bool {
        do {
            let user = try await Amplify.Auth.getCurrentUser()
            return !user.userId.isEmpty
        } catch {
            print("Failed to get current user: \(error.localizedDescription)")
            return false
        }
    }
    
    func getSignedUserIdIfExist() async -> String? {
        do {
            let user = try await Amplify.Auth.getCurrentUser()
            return user.userId
        } catch {
            print("Failed to get current user: \(error.localizedDescription)")
            return nil
        }
    }
    
    func getValidatedUserIdIfExist() async -> String? {
        do {
            let session = try await Amplify.Auth.fetchAuthSession()
            guard session.isSignedIn else {
                print("User is not signed in")
                return nil
            }
            
            if let cognitoSession = session as? AuthCognitoTokensProvider {
                do {
                    _ = try cognitoSession.getCognitoTokens().get()
                    _ = try await Amplify.Auth.fetchUserAttributes()
                    let user = try await Amplify.Auth.getCurrentUser()
                    return user.userId
                } catch {
                    print("Session expired or tokens invalid or user deleted: \(error.localizedDescription)")
                    return nil
                }
            }
            
            return nil
        } catch {
            print("Failed to fetch auth session: \(error.localizedDescription)")
            return nil
        }
    }
}
