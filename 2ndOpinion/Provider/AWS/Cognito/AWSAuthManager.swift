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

class AWSInitializer {
    static let shared = AWSInitializer()
    
    func configureAmplfy() {
        do {
            try Amplify.add(plugin: AWSCognitoAuthPlugin())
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
