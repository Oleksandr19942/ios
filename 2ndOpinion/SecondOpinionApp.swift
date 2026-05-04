
import SwiftUI

@main
struct SecondOpinionApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var appContainer = AppContainer()
    @UIApplicationDelegateAdaptor(PushService.self) var pushManager

    var body: some Scene {
        WindowGroup {
            ContentView()
                .withAppEnvironment(container: appContainer, pushManager: pushManager)
                .onChange(of: scenePhase) { _, newPhase in
                    guard newPhase == .active else { return }
                    MetaAnalyticsService.shared.requestTrackingAuthorizationIfNeeded()
                }
        }
    }
}
