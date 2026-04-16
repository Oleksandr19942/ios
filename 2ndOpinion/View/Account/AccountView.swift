//
//  AccountView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct AccountView: View {
    private enum PendingOverlayAction {
        case openSettings
        case openChildProfile
    }

    @Binding var isPresented: Bool
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var accountSessionManager: AccountSessionManager
    
    @State private var showSubscriptionSheet = false
    @State private var pendingOverlayAction: PendingOverlayAction?
    
    private var addChildAction: AddChildAction {
        userViewModel.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
    }

    private var isAddChildEnabled: Bool {
        addChildAction != .disableButton
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            UniversalHeaderView(
                leftImage: "closeAccount",
                rightImage: "accountSettings",
                title: "Account".localized,
                useCircleLeftButton: true,
                usePlainRightButton: true,
                onLeftTap: {
                    withAnimation(.spring()) {
                        isPresented = false
                    }
                },
                onRightTap: {
                    guard accountSessionManager.isSwitching == false else { return }
                    pendingOverlayAction = .openSettings
                    withAnimation(.spring()) {
                        isPresented = false
                    }
                }
            )
            .padding(.horizontal, 8)

            VStack(spacing: 16) {
                ForEach(userViewModel.sortedAssociatedAccounts, id: \.id) { user in
                    Button(action: {
                        Task {
                            await MainActor.run {
                                isPresented = false
                            }
                            await accountSessionManager.switchAccountFlow(user: user)
                        }
                    }) {
                        UserProfileItemView(user: user, userViewModel: userViewModel)
                    }
                    .disabled(accountSessionManager.isSwitching || user.id == userViewModel.activeAccount?.id)
                }
            }
            .padding(.top, 8)

            Button(action: {
                switch addChildAction {
                case .showChildProfile:
                    pendingOverlayAction = .openChildProfile
                    withAnimation(.spring()) {
                        isPresented = false
                    }
                case .showSubscriptionSheet:
                    showSubscriptionSheet = true
                case .disableButton:
                    break
                }
            }) {
                HStack(spacing: 12) {
                    Image(.addChild)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 14, height: 14)
                        .opacity(isAddChildEnabled ? 1 : 0.3)
                    
                    Text("Add profile".localized)
                        .foregroundColor(isAddChildEnabled ? .black : .gray)
                        .lineLimit(1)
                        .customFont(style: .bodyLMediumTight)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Color.black.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 22))
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom, 12)
                .disabled(accountSessionManager.isSwitching || !isAddChildEnabled)
        }
        .onAppear {
            hideKeyboard()
        }
        .onChange(of: isPresented) { _, isNowPresented in
            guard !isNowPresented else { return }
            guard let pendingOverlayAction else { return }

            self.pendingOverlayAction = nil
            switch pendingOverlayAction {
            case .openSettings:
                navigationManager.showSettingsView = true
            case .openChildProfile:
                navigationManager.showChildProfile = true
            }
        }
        .padding(.top, 8)
        .cornerRadius(32)
        .glassCardStyle(cornerRadius: 32, shadow: .top)
        .padding(.horizontal)
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
        }
    }
}
