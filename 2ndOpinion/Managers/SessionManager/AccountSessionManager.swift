import Foundation
import SwiftUI
import Amplify

final class AccountSessionManager: ObservableObject {
    @Published private(set) var isSwitching: Bool = false

    private let userViewModel: UserViewModel
    private let chatViewModel: ChatViewModel
    private let summeryViewModel: SummeryViewModel
    private let medicalRecordsViewModel: MedicalRecordsViewModel
    private let fileListViewModel: FileListViewModel

    init(
        userViewModel: UserViewModel,
        chatViewModel: ChatViewModel,
        summeryViewModel: SummeryViewModel,
        medicalRecordsViewModel: MedicalRecordsViewModel,
        fileListViewModel: FileListViewModel
    ) {
        self.userViewModel = userViewModel
        self.chatViewModel = chatViewModel
        self.summeryViewModel = summeryViewModel
        self.medicalRecordsViewModel = medicalRecordsViewModel
        self.fileListViewModel = fileListViewModel
    }

    @MainActor
    func switchAccountFlow(user selectedUser: User) async {
        startSwitchingUIState()
        defer { endSwitchingUIState() }

        prepareForAccountSwitch()
        let selectedUserID = selectedUser.id

        await userViewModel.switchAccountAsync(selectedAccount: selectedUser)

        async let userTask: Void = userViewModel.fetchUserByID(selectedUserID)
        async let savedItemsTask: [SavedItem] = chatViewModel.fetchSavedMessages(userID: selectedUserID)
        let (_, savedItems) = await (userTask, savedItemsTask)

        applySwitchResult(savedItems: savedItems)
    }

    @MainActor
    private func startSwitchingUIState() {
        isSwitching = true
    }

    @MainActor
    private func endSwitchingUIState() {
        isSwitching = false
    }

    @MainActor
    private func prepareForAccountSwitch() {
        chatViewModel.clearChatData()
        chatViewModel.stopListening()
        summeryViewModel.stopListening()
        userViewModel.stopUserSubscription()
        userViewModel.clearUserActiveUser()
        medicalRecordsViewModel.clearRecords()
        summeryViewModel.resetForAccountSwitch()
        fileListViewModel.clearFiles()
        userViewModel.clearLastActiveChat()
    }

    @MainActor
    private func applySwitchResult(savedItems: [SavedItem]) {
        chatViewModel.savedItems = savedItems
    }
}

