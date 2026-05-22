//
//  NavigationService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

enum ChatMainSectionTransition {
    static let duration: TimeInterval = 0.35
    static var animation: Animation { .easeInOut(duration: duration) }
}

class NavigationService: ObservableObject {
    @Published var showSettingsView: Bool = false
    @Published var showAccountView: Bool = false
    @Published var showChildProfile: Bool = false
    @Published var savedMessagesTrailingAccessoryIcon: ImageResource?
    @Published var lastActiveMainTab: MainTab = .profile
    @Published var opensChatRouteOnSearchTab: Bool = true
    /// True while the chat-list overlay is shown (from chat or saved messages).
    @Published var isChatListOverlayPresented: Bool = false
    @Published var isFilesPresentedInChat: Bool = false
    @Published var isBugReportPresentedInChat: Bool = false
    @Published var isSoapDetailsFlowPresented: Bool = false
    @Published var isMedicalRecordDetailsFlowPresented: Bool = false
    @Published var isUserProfileDetailsFlowPresented: Bool = false
    @Published var isUserProfileEditModeActive: Bool = false
    @Published var isSoapSearchPresented: Bool = false
    @Published var isMedicalRecordsSearchPresented: Bool = false

    @Published var activeRoute: Route = .chat
    @Published var chatMainSegmentIndex: Int = 0
    @Published var isChatMainScreenTransitionActive = false
    @Published var userProfileEditResetTrigger: Int = 0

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
