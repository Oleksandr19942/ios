//
//  PushManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.10.2025.
//

import SwiftUI
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import FirebaseCrashlytics

final class PushManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate, UIApplicationDelegate {
    @Published var fcmToken: String?
    
    private var pendingHandlers: [(String) -> Void] = []
    private let handlersQueue = DispatchQueue(label: "PushManager.handlersQueue")

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        MetaAnalyticsManager.shared.configureIfAvailable(application: application, launchOptions: launchOptions)
        
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self
        
        requestNotificationPermission()
        return true
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else {
                Crashlytics.crashlytics().log("Push permission denied")
                print("⚠️ Push permission denied")
                return
            }
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        Crashlytics.crashlytics().log("Failed to register for push notifications: \(error.localizedDescription)")
        print("❌ Failed to register for push notifications: \(error)")
    }
    
    private func updateToken(_ token: String) {
        fcmToken = token
        handlersQueue.sync {
            pendingHandlers.forEach { $0(token) }
            pendingHandlers.removeAll()
        }
    }
    
    func onFCMToken(_ handler: @escaping (String) -> Void) {
        handlersQueue.sync {
            if let token = fcmToken {
                handler(token)
            } else {
                pendingHandlers.append(handler)
            }
        }
    }
}

extension PushManager: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let token = fcmToken else {
            Crashlytics.crashlytics().log("Firebase Messaging returned nil FCM token")
            return
        }
        updateToken(token)
    }
}

extension PushManager {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let userInfo = notification.request.content.userInfo

        if let jsonData = try? JSONSerialization.data(withJSONObject: userInfo, options: [.prettyPrinted]),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            print("""
            📩 Push received in foreground (formatted):
            \(jsonString)
            """)
        } else {
            print("📩 Push received in foreground (raw): \(userInfo)")
        }
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        if let url = URL(string: "https://apps.apple.com/app/id6560104742") {
            DispatchQueue.main.async {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }

        completionHandler()
    }
}
