//
//  PushService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.10.2025.
//

import Amplify
import AWSS3StoragePlugin
import SwiftUI
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import FirebaseCrashlytics

final class PushService: NSObject, ObservableObject, UNUserNotificationCenterDelegate, UIApplicationDelegate {
    @Published var fcmToken: String?

    private var pendingHandlers: [(String) -> Void] = []
    private let handlersQueue = DispatchQueue(label: "PushService.handlersQueue")
    private let uploadJobRecovery = UploadJobRecoveryService()

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
#if DEBUG || APP_DEV
        if let options = FirebaseApp.app()?.options {
            print("🔥 Firebase projectID: \(options.projectID ?? "nil")")
            print("🔥 Firebase googleAppID: \(options.googleAppID)")
            print("🔥 Bundle ID: \(Bundle.main.bundleIdentifier ?? "nil")")
        }
#endif
        MetaAnalyticsService.shared.configureIfAvailable(application: application, launchOptions: launchOptions)
        
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self

        if let userInfo = launchOptions?[.remoteNotification] as? [AnyHashable: Any],
           NotificationTapRouter.shouldHandleColdStartRemoteNotification(userInfo) {
            NotificationTapRouter.handle(
                userInfo: userInfo,
                categoryIdentifier: NotificationTapRouter.categoryIdentifier(from: userInfo),
                body: NotificationTapRouter.alertBody(from: userInfo),
                title: NotificationTapRouter.alertTitle(from: userInfo)
            )
        }

        requestNotificationPermission()
        Task {
            await UploadSessionCleanup.onAppLaunch(recovery: uploadJobRecovery)
            await MainActor.run {
                self.recoverOrphanedJobIfNeeded()
            }
        }
        return true
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else {
                Crashlytics.crashlytics().log("Push permission denied")
                return
            }
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        refreshFCMToken()
    }

    func refreshFCMToken() {
        Messaging.messaging().token { [weak self] token, error in
            if let error {
                Crashlytics.crashlytics().log("FCM token fetch failed: \(error.localizedDescription)")
                return
            }
            guard let token else { return }
            self?.updateToken(token)
        }
    }
    
    func application(
        _ application: UIApplication,
        handleEventsForBackgroundURLSession identifier: String,
        completionHandler: @escaping () -> Void
    ) {
        AWSInitializer.shared.configureAmplfy()

        let callOnce = CallOnce(completionHandler)

        var bgTaskID = UIBackgroundTaskIdentifier.invalid
        bgTaskID = UIApplication.shared.beginBackgroundTask {
            UIApplication.shared.endBackgroundTask(bgTaskID)
            callOnce()
        }

        Task {
            defer {
                UIApplication.shared.endBackgroundTask(bgTaskID)
                callOnce()
            }

            await Amplify.Storage.handleBackgroundEvents(identifier: identifier)

            guard let job = UploadJobStore.shared.claimPendingJob() else { return }

            if await uploadJobRecovery.reconcileAndFinalizeIfPossible(job: job) {
                return
            }
            await uploadJobRecovery.process(job: job, notify: true)
        }
    }

    private func recoverOrphanedJobIfNeeded() {
        guard let job = UploadJobStore.shared.claimPendingJob() else { return }

        if UploadJobStore.shared.isBatchCompleted(paths: job.s3Paths) {
            UploadJobStore.shared.clear()
            return
        }

        let decision = uploadJobRecovery.recoveryDecision(for: job)
        guard decision == .recover else {
            handleSkippedOrphanRecovery(job: job, decision: decision)
            return
        }

        var bgTaskID = UIBackgroundTaskIdentifier.invalid
        bgTaskID = UIApplication.shared.beginBackgroundTask {
            UIApplication.shared.endBackgroundTask(bgTaskID)
        }

        Task {
            defer { UIApplication.shared.endBackgroundTask(bgTaskID) }
            if await uploadJobRecovery.reconcileAndFinalizeIfPossible(job: job) {
                return
            }
            await uploadJobRecovery.process(job: job, notify: false)
        }
    }

    private func handleSkippedOrphanRecovery(
        job: PendingUploadJob,
        decision: UploadRecoveryDecision
    ) {
        switch decision {
        case .skipAlreadyCompleted:
            UploadJobStore.shared.clear()
        case .skipInFlightGrace:
            UploadJobStore.shared.save(job)
            Task {
                if await uploadJobRecovery.reconcileAndFinalizeIfPossible(job: job) {
                    return
                }
                uploadJobRecovery.scheduleInFlightReconciliation(for: job)
            }
        case .skipNoPaths:
            UploadJobStore.shared.clear()
        case .skipTooRecent, .recover:
            UploadJobStore.shared.save(job)
        }
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        Crashlytics.crashlytics().log("Failed to register for push notifications: \(error.localizedDescription)")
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

private final class CallOnce: @unchecked Sendable {
    private let lock = NSLock()
    private var called = false
    private let body: () -> Void

    init(_ body: @escaping () -> Void) { self.body = body }

    func callAsFunction() {
        lock.lock()
        defer { lock.unlock() }
        guard !called else { return }
        called = true
        body()
    }
}

extension PushService: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let token = fcmToken else {
            Crashlytics.crashlytics().log("Firebase Messaging returned nil FCM token")
            refreshFCMToken()
            return
        }
        updateToken(token)
    }
}

extension PushService {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let content = response.notification.request.content
        NotificationTapRouter.handle(
            userInfo: content.userInfo,
            categoryIdentifier: content.categoryIdentifier,
            body: content.body,
            title: content.title
        )

        completionHandler()
    }
}
