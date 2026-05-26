import SwiftUI

struct AppEnvironmentModifier: ViewModifier {
    let container: AppContainer
    let pushManager: PushService

    func body(content: Content) -> some View {
        content
            .environmentObject(container.userViewModel)
            .environmentObject(container.chatViewModel)
            .environmentObject(container.accountSessionManager)
            .environmentObject(container.fileUploadViewModel)
            .environmentObject(container.fileListViewModel)
            .environmentObject(container.linkListManager)
            .environmentObject(container.medicalRecordsViewModel)
            .environmentObject(container.createMedicalRecordViewModel)
            .environmentObject(container.attachmentViewModel)
            .environmentObject(container.subscriptionViewModel)
            .environmentObject(container.medicationInfoViewModel)
            .environmentObject(container.websiteManager)
            .environmentObject(container.summaryViewModel)
            .environmentObject(container.languageManager)
            .environmentObject(container.navigationManager)
            .environmentObject(container.noteViewModel)
            .environmentObject(container.appleHealthViewModel)
            .environment(container.networkMonitor)
            .modelContainer(container.modelContainer.container)
            .environmentObject(pushManager)
            .onAppear {
                UploadRecoveryUIRefreshCoordinator.shared.configure(
                    medicalRecordsViewModel: container.medicalRecordsViewModel
                )
            }
    }
}

extension View {
    func withAppEnvironment(
        container: AppContainer,
        pushManager: PushService
    ) -> some View {
        modifier(AppEnvironmentModifier(container: container, pushManager: pushManager))
    }
}
