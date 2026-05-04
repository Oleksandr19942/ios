//
//  AccountInformation.swift
//  2ndOpinion
//
//  Created by Nikandr on 18.09.2024.
//

import SwiftUI

struct AccountProfileView: View {
    @StateObject var healthKitManager = HealthKitService.shared
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var pushManager: PushService
    @Environment(NetworkMonitor.self) private var networkMonitor
    @StateObject private var FCMTokenVM = FCMTokenViewModel()
    
    var onFinish: ((OnboardingStep) -> Void)? = nil
    
    @State private var navigateToEditName = false
    @State private var isHealthDataAuthorized = false
    @State private var selectGender = false
    @State private var actions = [
        "male".localized,
        "female".localized,
        "prefer_not_to_say".localized
    ]
    
    @State private var birthday: String?
    @State private var gender = ""
    @State private var isBirthdayPickerVisible: Bool = false
    @State private var showAlert = false
    
    var body: some View {
        NavigationStack {
            VStack() {
                ScrollView {
                    AccountHeaderView()
                    UniversalSectionView {
                        VStack(spacing: 0) {
                            HStack {
                                Text("name".localized)
                                    .customFont(style: .bodyLRegular16_20)
                                Spacer()
                                Text(userViewModel.user?.displayName?.lowercased() == "unknown" ? "please_specify".localized : (userViewModel.user?.displayName ?? ""))
                                    .customFont(style: .bodyLRegular16_20)
                                    .foregroundColor(.gray)
                                Image(.arrowRightGray)
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                navigateToEditName = true
                                isBirthdayPickerVisible = false
                            }
                            
                            UniversalDivider()
                            
                            BirthdayPickerView(
                                birthday: $birthday,
                                isPickerVisible: $isBirthdayPickerVisible,
                                user: userViewModel.user,
                                healthKitDateOfBirth: healthKitManager.dateOfBirth,
                                isHealthDataAuthorized: isHealthDataAuthorized,
                                isSpecialCaseAccount: true
                            )
                            .padding(.horizontal, 16)
                            .frame(height: isBirthdayPickerVisible ? nil : 44)
                            .animation(.easeInOut, value: isBirthdayPickerVisible)
                            
                            UniversalDivider()
                            HStack {
                                Text("gender".localized)
                                    .customFont(style: .bodyLRegular16_20)
                                Spacer()
                                Text(userViewModel.user?.gender ?? "please_specify".localized)
                                    .customFont(style: .bodyLRegular16_20)
                                    .foregroundColor(.gray)
                                Image(.arrowRightGray)
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectGender = true
                                isBirthdayPickerVisible = false
                            }
                            .actionSheet(isPresented: $selectGender) {
                                ActionSheet(
                                    title: Text("gender".localized),
                                    message: Text("select_gender_message".localized),
                                    buttons: actionSheetButtons()
                                )
                            }
                        }
                    }
                    .padding(.top, 16)
                    .onAppear {
                        Task {
                            await userViewModel.updateLanguage(LanguageService.shared.currentLanguage)
                        }
                        if let userId = userViewModel.user?.id {
                            FCMTokenVM.observeDeviceToken(pushManager: pushManager, userId: userId)
                        }
                        Task {
                            await HealthKitSyncService.shared.updateAllFromHealthKit(
                                healthKitWeight: Double(healthKitManager.weight),
                                healthKitHeight: Double(healthKitManager.height),
                                healthKitDateOfBirth: healthKitManager.dateOfBirth,
                                healthKitGender: healthKitManager.biologicalSex,
                                healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
                                healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
                                sleepHoursToday: healthKitManager.sleepLevel.description,
                                bloodType: healthKitManager.bloodType,
                                isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                                isConnected: healthKitManager.isHealthKitActive,
                                userViewModel: userViewModel
                            )
                        }
                    }
                    if !isBirthdayPickerVisible && userViewModel.isFormIncomplete {
                        HStack {
                            Text(userViewModel.user?.incompleteFieldsMessage ?? "")
                                .customFont(style: .bodySRegular)
                                .foregroundColor(Color(hex: "#FF3B2F"))
                                .font(.footnote)
                                .padding(.horizontal, 16)
                            Spacer()
                        }
                    }
                }
                Spacer()
                
                Button(action: {
                    Task {
                        chatViewModel.showMenu = false
                        onFinish?(.accountProfile)
                    }
                }) {
                    Text("confirm".localized)
                        .customFont(style: .buttonL)
                        .frame(height: 48)
                        .frame(maxWidth: .infinity)
                        .background(userViewModel.isFormIncomplete ? Color(.gray) : Color(.blue43))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 26)
                }
                .disabled(userViewModel.isFormIncomplete)
            }
            .background(Color.background)
            .onChange(of: userViewModel.user) { user in
                if let user = user, user.birthday == nil {
                    showAlert = true
                }
            }
            .sheet(isPresented: $navigateToEditName) {
                ProfileNameEditorView(addsSheetTopPadding: true)
            }
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("important".localized),
                    message: Text("minimum_age_message".localized),
                    dismissButton: .default(Text("OK"))
                )
            }
            .overlay {
                if !networkMonitor.isConnected {
                    NetworkErrorLabel()
                }
            }
        }
    }
    
    private func actionSheetButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = actions.map { text in
                .default(Text(text), action: {
                    gender = text
                    if var updatedUser = userViewModel.user {
                        updatedUser.gender = gender
                        Task {
                            await userViewModel.updateUser(user: updatedUser)
                        }
                    }
                })
        }
        buttons.append(.cancel())
        return buttons
    }
}
