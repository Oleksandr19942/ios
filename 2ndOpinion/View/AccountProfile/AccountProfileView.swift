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
    @Environment(NetworkMonitor.self) private var networkMonitor
    
    @State private var navigateToEditName = false
    @State private var navigateToSyncAppleHealth = false
    @State private var navigateToChat = false
    @State private var isHealthDataAuthorized = false
    @State private var selectGender = false
    @State private var actions = ["Male", "Female", "Prefer not to say"]
    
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
    
    var incompleteFieldsMessage: String {
        var missingFields: [String] = []
        
        if user.displayName?.isEmpty == true || user.displayName?.lowercased() == "unknown" {
            missingFields.append("name")
        }
        if (user.gender ?? "").isEmpty || user.gender?.lowercased() == "not set" {
            missingFields.append("gender")
        }
        if user.birthday == nil {
            missingFields.append("date of birth")
        }
        
        switch missingFields.count {
        case 0:
            return ""
        case 1:
            return "\(missingFields[0].capitalized) is required to proceed. Please complete this field to continue."
        case 2:
            return "\(missingFields[0].capitalized) and \(missingFields[1]) are required to proceed. Please complete these fields to continue."
        case 3:
            return "Name, gender, and date of birth are required to proceed. Please complete these fields to continue."
        default:
            return "Please complete all required fields to continue."
        }
    }
    
    var body: some View {
        
        VStack {
            Spacer().frame(height: 52)
            
            Text("Account Information")
                .customFont(style: TypographyStyle.h1Bold)
                .multilineTextAlignment(.center)
            
            Spacer().frame(height: 16)
            
            Text("Please verify your personal information.")
                .customFont(style: TypographyStyle.bodyLRegular)
                .multilineTextAlignment(.center)
            
            ZStack(alignment: .topLeading) {
                Form {
                    Section {
                        HStack {
                            Text("Name")
                                .customFont(style: TypographyStyle.bodyLRegular)
                            Spacer()
                            Text(userViewModel.user?.displayName?.lowercased() == "unknown" ? "Please specify" : (userViewModel.user?.displayName ?? ""))
                                .foregroundColor(.gray)
                            Image(.arrowRightGray)
                        }
                        .onTapGesture {
                            navigateToEditName = true
                            isBirthdayPickerVisible = false
                        }
                        HStack {
                            Text("Gender")
                                .customFont(style: TypographyStyle.bodyLRegular)
                            Spacer()
                            Text(userViewModel.user?.gender ?? "Please specify")
                                .foregroundColor(.gray)
                            Image(.arrowRightGray)
                        }
                        .onTapGesture {
                            selectGender = true
                            isBirthdayPickerVisible = false
                        }
                        .actionSheet(isPresented: $selectGender) {
                            ActionSheet(
                                title: Text("Gender"),
                                message: Text("Select your gender assigned at birth."),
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
                            .frame(height: 160)
                        Text(incompleteFieldsMessage)
                            .customFont(style: TypographyStyle.bodySRegular)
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
                }
            }) {
                Text("Continue")
                    .fontWeight(.semibold)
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
        .background(Color(.grey242))
        .fullScreenCover(isPresented: $navigateToChat) {
            ChatView()
        }
        .fullScreenCover(isPresented: $navigateToEditName) {
            EditNameView(user: user)
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("IMPORTANT"),
                message: Text("A minimum allowed age is 16."),
                dismissButton: .default(Text("OK"))
            )
        }
        .overlay {
            if !networkMonitor.isConnected {
                NetworkErrorLabel()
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
