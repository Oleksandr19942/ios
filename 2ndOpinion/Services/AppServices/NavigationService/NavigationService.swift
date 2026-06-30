//
//  NavigationService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import Combine
import SwiftUI

enum ChatMainSectionTransition {
    static let duration: TimeInterval = 0.35
    static var animation: Animation { .easeInOut(duration: duration) }
}

enum UploadDeepLink {
    case complete
    case review
}

@MainActor
final class NavigationService: ObservableObject {
    @Published var showSettingsView: Bool = false
    @Published var showAccountView: Bool = false
    @Published var showChildProfile: Bool = false
    @Published var savedMessagesTrailingAccessoryIcon: ImageResource?
    @Published var lastActiveMainTab: MainTab = .profile
    @Published var opensChatRouteOnSearchTab: Bool = true
    @Published var isChatListOverlayPresented: Bool = false
    @Published var isSavedMessagesPresentedFromChatList: Bool = false
    @Published var chatListNotesShowOptions: Bool = false
    @Published var isFilesPresentedInChat: Bool = false
    @Published var isBugReportPresentedInChat: Bool = false
    @Published var isSoapDetailsFlowPresented: Bool = false
    @Published var isMedicalRecordDetailsFlowPresented: Bool = false
    @Published var isUserProfileDetailsFlowPresented: Bool = false
    @Published var isUserProfileEditModeActive: Bool = false
    @Published var isSoapSearchPresented: Bool = false
    @Published var isMedicalRecordsSearchPresented: Bool = false
    @Published var isChatSearchPresented: Bool = false
    @Published var shouldOpenUploadsSheetOnRecordsTab: Bool = false
    @Published var pendingUploadDeepLink: UploadDeepLink?
    @Published var pendingChatDeepLink: FollowUpNotificationDeepLink?
    @Published var isFullScreenMediaViewerPresented: Bool = false

    @Published var activeRoute: Route = .chat
    @Published var chatMainSegmentIndex: Int = 0
    @Published var isChatMainScreenTransitionActive = false
    @Published var userProfileEditResetTrigger: Int = 0

    private var deepLinkCancellables = Set<AnyCancellable>()

    init() {
        NotificationCenter.default.publisher(for: .uploadCompleteDeepLinkTapped)
            .sink { [weak self] _ in self?.setPendingUploadDeepLink(.complete) }
            .store(in: &deepLinkCancellables)

        NotificationCenter.default.publisher(for: .uploadReviewDeepLinkTapped)
            .sink { [weak self] _ in self?.setPendingUploadDeepLink(.review) }
            .store(in: &deepLinkCancellables)

        NotificationCenter.default.publisher(for: .followUpNotificationTapped)
            .sink { [weak self] notification in
                guard let link = FollowUpNotificationDeepLinkEvents.deepLink(
                    fromEventUserInfo: notification.userInfo
                ) else { return }
                self?.setPendingChatDeepLink(link)
            }
            .store(in: &deepLinkCancellables)

        NotificationTapRouter.applyStoredDeepLinks(to: self)
    }

    func setPendingChatDeepLink(_ link: FollowUpNotificationDeepLink) {
        pendingChatDeepLink = link
        opensChatRouteOnSearchTab = true
    }

    /// Returns the pending follow-up deep link only after the target chat is available.
    /// Keeps `pendingChatDeepLink` set until resolution succeeds so cold-start races can retry.
    func resolvePendingChatDeepLink(
        chatViewModel: ChatViewModel,
        userId: String
    ) async -> FollowUpNotificationDeepLink? {
        guard let link = pendingChatDeepLink else { return nil }

        let normalizedUserId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedUserId.isEmpty else { return nil }

        if chatViewModel.chats.isEmpty {
            chatViewModel.loadChatsFromLocal(userId: normalizedUserId)
            await chatViewModel.fetchChats(normalizedUserId)
        }

        if !chatViewModel.chats.contains(where: { $0.id == link.chatId }) {
            await chatViewModel.fetchChats(normalizedUserId)
        }

        guard chatViewModel.chats.contains(where: { $0.id == link.chatId }) else {
            return nil
        }

        pendingChatDeepLink = nil
        return link
    }

    /// Opens the notification target chat and clears the pending deep link once the chat list contains it.
    @discardableResult
    func consumePendingChatDeepLink(
        chatViewModel: ChatViewModel,
        userId: String
    ) async -> Bool {
        guard let link = await resolvePendingChatDeepLink(
            chatViewModel: chatViewModel,
            userId: userId
        ),
              let chat = chatViewModel.chats.first(where: { $0.id == link.chatId }) else {
            return false
        }

        await chatViewModel.switchToChat(chat, skip: false, waitForMessages: true)

        if let subtitle = link.subtitle, !subtitle.isEmpty {
            await chatViewModel.appendFollowUpNotificationMessage(
                chatId: link.chatId,
                subtitle: subtitle,
                notificationId: link.notificationId
            )
        }

        return true
    }

    func setPendingUploadDeepLink(_ link: UploadDeepLink) {
        pendingUploadDeepLink = link
    }

    /// Keeps tab bar and ChatList overlay flags in sync while navigating inside ChatList.
    func syncChatListNestedNavigation(isNotesOpen: Bool, isMediaLibraryOpen: Bool) {
        isSavedMessagesPresentedFromChatList = isNotesOpen
        isFilesPresentedInChat = isMediaLibraryOpen
        isChatListOverlayPresented = !isNotesOpen
        if !isNotesOpen {
            chatListNotesShowOptions = false
        }
    }

    func resetChatListOverlayState() {
        isChatListOverlayPresented = false
        isSavedMessagesPresentedFromChatList = false
        isFilesPresentedInChat = false
        chatListNotesShowOptions = false
    }

    var shouldShowCustomTabBar: Bool {
        !isChatListOverlayPresented
        && !isFilesPresentedInChat
        && !isBugReportPresentedInChat
        && !isSoapDetailsFlowPresented
        && !isMedicalRecordDetailsFlowPresented
        && !isUserProfileDetailsFlowPresented
        && !isUserProfileEditModeActive
        && !isSoapSearchPresented
        && !isMedicalRecordsSearchPresented
        && !isChatSearchPresented
        && !isFullScreenMediaViewerPresented
    }

    func navigate(to route: Route) {
        activeRoute = route
        syncChatMainSegmentIndexToActiveRoute()
    }

    func navigateToChatMainSection(_ route: Route) {
        withAnimation(ChatMainSectionTransition.animation) {
            navigate(to: route)
        }
    }

    func beginChatMainScreenTransition() {
        isChatMainScreenTransitionActive = true
    }

    func endChatMainScreenTransition() {
        isChatMainScreenTransitionActive = false
    }

    func syncChatMainSegmentIndexToActiveRoute() {
        switch activeRoute {
        case .chat:
            chatMainSegmentIndex = 0
        case .savedMessages:
            chatMainSegmentIndex = 1
        default:
            break
        }
    }

    func triggerUserProfileEditReset() {
        userProfileEditResetTrigger += 1
    }
}
