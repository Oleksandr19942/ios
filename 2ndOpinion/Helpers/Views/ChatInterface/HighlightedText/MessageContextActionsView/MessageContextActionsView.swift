//
//  MessageContextActionsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.01.2026.
//

import SwiftUI

struct MessageContextActionsView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var appleHealthViewModel: AppleHealthViewModel

    let isUser: Bool
    let messageId: String
    let links: [String?]?
    let showLinksButton: Bool
    let actions: [CustomActionsTypeData]?
    let showsCopyAction: Bool

    let onCopy: () -> Void
    let onSave: () -> Void
    let onShare: () -> Void
    let onLike: () -> Void
    let onDislike: () -> Void

    let isBookmarked: Bool
    let likeStatus: Int
    
    @State private var showSubscriptionSheet = false
    @State private var showAppleHealthSync = false

    var body: some View {
        if !chatViewModel.isSelectingMessages {
            VStack(alignment: .leading, spacing: 4) {

                if !isUser {
                    HStack(spacing: 8) {
                        AssistantMessageActionBar(
                            showsCopyAction: showsCopyAction,
                            onCopy: onCopy,
                            onSave: onSave,
                            onShare: onShare,
                            onLike: onLike,
                            onDislike: onDislike,
                            isBookmarked: isBookmarked,
                            likeStatus: likeStatus
                        )

                        if let links = links, showLinksButton {
                            LinksButtonView(
                                links: links,
                                messageId: messageId
                            )
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                        }
                    }
                    .animation(.easeInOut(duration: 0.25), value: showLinksButton)
                }

                if userViewModel.user?.accountType != .child {
                    if actions?.contains(where: { $0.action == .createNewUser }) == true {
                        CreateChildChatButton(title: "Create child account".localized) {
                            let action = userViewModel.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
                            switch action {
                            case .showChildProfile:
                                navigationManager.showChildProfile = true
                            case .showSubscriptionSheet:
                                showSubscriptionSheet = true
                            case .disableButton:
                                break
                            }
                        }
                    }
                    if actions?.contains(where: { $0.action == .connectAppleHealth }) == true {
                        CreateChildChatButton(title: "connect_apple_health".localized) {
                            showAppleHealthSync = true
                        }
                    }
                }
                
                if actions?.contains(where: { $0.action == .changeUser }) == true {
                    CreateChildChatButton(title: "SwitchAccount".localized) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            navigationManager.showAccountView = true
                        }
                    }
                }
            }
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showAppleHealthSync) {
                SyncAppleHealthView(
                    isFromProfile: true,
                    onProfileFinish: { didConnect in
                        if didConnect {
                            let manager = HealthKitManager.shared
                            Task {
                                await HealthKitSyncManager.shared.updateAllFromHealthKit(
                                    healthKitWeight: Double(manager.weight),
                                    healthKitHeight: Double(manager.height),
                                    healthKitDateOfBirth: manager.dateOfBirth,
                                    healthKitGender: manager.biologicalSex,
                                    healthKitAlcoholConsumption: manager.alcoholConsumptionType.rawValue,
                                    healthKitActivityLevel: manager.activityLevel.rawValue,
                                    sleepHoursToday: manager.sleepLevel.description,
                                    bloodType: manager.bloodType,
                                    isHealthDataAuthorized: manager.isHealthDataAuthorized(for: manager.allTypes),
                                    isConnected: manager.isHealthKitActive,
                                    userViewModel: userViewModel
                                )
                            }
                        }
                    }
                )
                .environmentObject(userViewModel)
                .environmentObject(appleHealthViewModel)
            }
        }
    }
}
