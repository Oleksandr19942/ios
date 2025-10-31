//
//  AccountInformation.swift
//  2ndOpinion
//
//  Created by Nikandr on 18.09.2024.
//

import SwiftUI

struct AccountProfileView: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var pushManager: PushManager
    @Environment(NetworkMonitor.self) private var networkMonitor
    @StateObject private var FCMTokenVM = FCMTokenViewModel()
    
    @State private var navigateToEditName = false
    @State private var navigateToSyncAppleHealth = false
    @State private var navigateToChat = false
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
    @State private var showAlert = true
    var user: UserDataModel
    
    var isFormIncomplete: Bool {
        user.birthday == nil ||
        (user.gender ?? "").isEmpty ||
        user.gender?.lowercased() == "not set" ||
        user.displayName?.isEmpty == true ||
        user.displayName?.lowercased() == "unknown"
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer().frame(height: 52)
                
                Text("account_information".localized)
                    .customFont(style: TypographyStyle.h2Bold)
                    .multilineTextAlignment(.center)
                
                Spacer().frame(height: 3)
                
                Text("verify_information".localized)
                    .foregroundColor(Color.black.opacity(0.56))
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .multilineTextAlignment(.center)
                
                ZStack(alignment: .topLeading) {
                    Form {
                        Section {
                            HStack {
                                Text("name".localized)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                Spacer()
                                Text(userViewModel.user?.displayName?.lowercased() == "unknown" ? "please_specify".localized : (userViewModel.user?.displayName ?? ""))
                                    .foregroundColor(.gray)
                                Image(.arrowRightGray)
                            }
                            .onTapGesture {
                                navigateToEditName = true
                                isBirthdayPickerVisible = false
                            }
                            HStack {
                                Text("gender".localized)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                Spacer()
                                Text(userViewModel.user?.gender ?? "please_specify".localized)
                                    .foregroundColor(.gray)
                                Image(.arrowRightGray)
                            }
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
                            VStack {
                                BirthdayPickerView(
                                    birthday: $birthday,
                                    isPickerVisible: $isBirthdayPickerVisible,
                                    user: user,
                                    healthKitDateOfBirth: healthKitManager.dateOfBirth,
                                    isHealthDataAuthorized: isHealthDataAuthorized,
                                    isSpecialCaseAccount: true
                                )
                            }
                        }
                    }
                    .scrollDisabled(!isBirthdayPickerVisible)
                    .onAppear {
                        isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
                        showAlert = true
                        Task {
                            await userViewModel.updateLanguage(LanguageManager.shared.currentLanguage)
                          }
                        FCMTokenVM.observeDeviceToken(pushManager: pushManager, userId: user.id)
                        HealthKitSyncManager.shared.updateAllFromHealthKit(
                            healthKitWeight: Double(healthKitManager.weight),
                            healthKitHeight: Double(healthKitManager.height),
                            healthKitDateOfBirth: healthKitManager.dateOfBirth,
                            healthKitGender: healthKitManager.biologicalSex,
                            healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
                            healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
                            isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                            userViewModel: userViewModel
                        )
                    }
                    
                    if !isBirthdayPickerVisible && isFormIncomplete {
                        VStack {
                            Spacer()
                                .frame(height: {
                                     if #available(iOS 26, *) {
                                         return 180
                                     } else {
                                         return 160
                                     }
                                 }())
                            Text(user.incompleteFieldsMessage)
                                .customFont(style: .bodySRegular)
                                .foregroundColor(Color(hex: "#FF3B2F"))
                                .font(.footnote)
                                .padding(.horizontal, 28)
                                .padding(.top)
                        }
                    }
                }
                
                Button(action: {
                    Task {
                        navigateToChat = true
                        chatViewModel.showMenu = false
                    }
                }) {
                    Text("confirm".localized)
                        .customFont(style: .buttonL)
                        .frame(height: 48)
                        .frame(maxWidth: .infinity)
                        .background(isFormIncomplete ? Color(.gray) : Color(.blue43))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 26)
                }
                .disabled(isFormIncomplete)
            }
            .background(Color.background)
            .navigationDestination(isPresented: $navigateToChat) {
                SyncLocationView(userViewModel: userViewModel)
            }
            .navigationDestination(isPresented: $navigateToEditName) {
                EditNameView()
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
