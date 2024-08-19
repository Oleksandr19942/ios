//
//  SceneDelegate.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.08.2024.
//

import Foundation
import SwiftUI
//import SwiftUI_NotificationBanner

class SceneDelegate: UIResponder, UIWindowSceneDelegate, ObservableObject {
    
    var notificationHandler: DYNotificationHandler? {
        didSet {
            setupNotificationWindow()
        }
    }
    
    var notificationWindow: UIWindow?
    weak var windowScene: UIWindowScene?
    
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        windowScene = scene as? UIWindowScene
    }
    
    func setupNotificationWindow() {
        guard let windowScene = windowScene, let notificationHandler = notificationHandler else {
            
            return
        }
        
        let notificationViewController = UIHostingController(rootView: CallView().environmentObject(notificationHandler))
        notificationViewController.view.backgroundColor = .clear
        
        let notificationWindow = PassThroughWindow(windowScene: windowScene)
        notificationWindow.rootViewController = notificationViewController
        notificationWindow.isHidden = false
        self.notificationWindow = notificationWindow
    }
}
