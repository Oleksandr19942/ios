//
//  UserProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import SwiftUI
import Amplify

struct UserProfile: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(NetworkMonitor.self) private var networkMonitor
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @StateObject var healthKitManager = HealthKitManager.shared
    @Binding var openUserProfile: Bool
    
    @State private var selectedImage: UIImage?
    @State private var isShowingPhotoPicker = false
    @State private var openLogIn = false
    
    @State private var birthday: String?
    @State private var height: String = ""
    @State private var phoneNumber: String = ""
    @State private var temporaryWeight: String = ""
    
    @State private var typeToEdit: AppleHealthType? = nil
    @State private var navigateToAppleHealthTypePage = false
    @State private var navigateToEditName = false
    @State private var isHealthDataAuthorized = false
    
    @State private var activePicker: PickerType? = nil
    @State private var isWeightPickerVisible: Bool = false
    @State private var isHeightPickerVisible: Bool = false
    @State private var isBirthdayPickerVisible: Bool = false
    @State private var navigateToAppleHealthSync = false
    @State private var showSubscriptionSheet = false
    @State private var navigateToMedications = false
    
    //Hardcoded value as for now to extend it in future
    private let isPremiumUser: Bool = false
    private let converter = UnitConverter()
    var user: UserDataModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section { } header: {
                    UserProfileHeaderView(
                        selectedImage: $selectedImage,
                        isShowingPhotoPicker: $isShowingPhotoPicker,
                        user: user
                    )
                }
                .textCase(nil)
                
                UserDetailRowView(
                    label: "Subscription",
                    value: {
                        if subscriptionViewModel.isPremiumUser {
                            if let days = subscriptionViewModel.remainingDays {
                                return "Premium • \(days) days left"
                            } else {
                                return "Premium"
                            }
                        } else {
                            return "Free Plan"
                        }
                    }(),
                    valueColor: subscriptionViewModel.isPremiumUser ? .green : .gray,
                    onRowTap: {
                        if !subscriptionViewModel.isPremiumUser {
                            showSubscriptionSheet = true
                        }
                    }
                )
                .sheet(isPresented: $showSubscriptionSheet) {
                    SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                        .environmentObject(subscriptionViewModel)
                }
                
//                UserDetailSectionView(
//                    isPremiumUser: isPremiumUser,
//                    phoneNumber: $phoneNumber,
//                    user: user
//                )
//                .listSectionSpacing(16)
                
                UserDetailRowView(
                    label: "Apple Health",
                    value: (healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) ? "Connected" : "Not Connected",
                    valueColor: (healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) ? .green : .red,
                    isNavigatable: !(healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)),
                    onRowTap: {
                        if !(healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) {
                            navigateToAppleHealthSync = true
                        }
                    }
                )
                
                Section {
                    UserDetailRowView(
                        label: "Name",
                        value: userViewModel.user?.displayableName ?? "",
                        isNavigatable: true,
                        onRowTap: {
                            navigateToEditName = true
                        }
                    )
                    
                    VStack {
                        BirthdayPickerView(
                            birthday: $birthday,
                            isPickerVisible: Binding(
                                get: { activePicker == .birthday },
                                set: { isVisible in
                                    activePicker = isVisible ? .birthday : nil
                                }
                            ),
                            user: user,
                            healthKitDateOfBirth: healthKitManager.dateOfBirth,
                            isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
                        )
                    }
                    
                    UserDetailRowView(
                        label: "Gender",
                        value: userViewModel.user?.gender ?? healthKitManager.biologicalSex,
                        isNavigatable: true,
                        actionTitle: "Gender",
                        actionMessage: "Select your gender assigned at birth.",
                        actions: ["Male", "Female", "Prefer not to say"],
                        onValueChanged: { newValue in
                            Task {
                                var updatedUser = user
                                updatedUser.gender = newValue
                                await userViewModel.updateUser(user: updatedUser)
                            }
                        }
                    )
                    
                    VStack {
                        HeightPickerView(
                            height: $height,
                            isPickerVisible: Binding(
                                get: { activePicker == .height },
                                set: { isVisible in
                                    activePicker = isVisible ? .height : nil
                                }
                            ),
                            user: user,
                            healthKitHeight: Double(healthKitManager.height),
                            isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
                        )
                    }
                    
                    VStack {
                        WeightPickerView(
                            weight: $temporaryWeight,
                            isPickerVisible: Binding(
                                get: { activePicker == .weight },
                                set: { isVisible in
                                    activePicker = isVisible ? .weight : nil
                                }
                            ),
                            user: user,
                            healthKitWeight: Double(healthKitManager.weight),
                            isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
                        )
                    }
                    
                    UserDetailRowView(
                        label: "Smoking",
                        value: userViewModel.user?.smoking ?? "",
                        isNavigatable: true,
                        actionTitle: "Smoking",
                        actionMessage: "Select smoking status",
                        actions: ["Non-smoker", "Smoker", "Former smoker"],
                        onValueChanged: { newSmoking in
                            Task {
                                var updatedUser = user
                                updatedUser.smoking = newSmoking
                                await userViewModel.updateUser(user: updatedUser)
                            }
                        }
                    )
                    
                    UserDetailRowView(
                        label: "Alcohol Consumption",
                        value: userViewModel.user?.alcohol ?? "",
                        isNavigatable: true,
                        actionTitle: "Alcohol Consumption",
                        actionMessage: "Select alcohol consumption frequency",
                        actions: ["Never", "Occasionally", "Socially", "Regularly", "Heavy"],
                        onValueChanged: { newAlcohol in
                            Task {
                                var updatedUser = user
                                updatedUser.alcohol = newAlcohol
                                await userViewModel.updateUser(user: updatedUser)
                                
                                DispatchQueue.main.async {
                                    self.healthKitManager.alcoholConsumptionType = AlcoholConsumptionTypes(rawValue: newAlcohol) ?? .never
                                }
                            }
                        }
                    )
                    
                    UserDetailRowView(
                        label: "Activity Level",
                        value: userViewModel.user?.activity ?? "",
                        isNavigatable: true,
                        actionTitle: "Activity Level",
                        actionMessage: "Select activity level",
                        actions: ["Sedentary", "Active", "Very active"],
                        onValueChanged: { newActivity in
                            Task {
                                var updatedUser = user
                                updatedUser.activity = newActivity
                                await userViewModel.updateUser(user: updatedUser)
                                
                                DispatchQueue.main.async {
                                    self.healthKitManager.activityLevel = ActivityLevelTypes(rawValue: newActivity) ?? .sedentary
                                }
                            }
                        }
                    )
                    .buttonStyle(BorderlessButtonStyle())
                    
                    UserDetailRowView(
                        label: "Conditions",
                        value: userViewModel.user?.medicalConditions ?? "",
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .conditions
                            navigateToAppleHealthTypePage = true
                        }
                    )
                    
                    UserDetailRowView(
                        label: "Medications",
                        value: userViewModel.user?.medications ?? "",
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .medications
                            navigateToAppleHealthTypePage = true
                        }
                    )
                    
//                    UserDetailRowView(
//                        label: "Medications",
//                        value: userViewModel.user?.medications ?? "",
//                        isNavigatable: true,
//                        onRowTap: {
//                            navigateToMedications = true
//                        }
//                    )
//                    .navigationDestination(isPresented: $navigateToMedications) {
//                        MedicationsView()
//                    }
                    
                    UserDetailRowView(
                        label: "Allergies",
                        value: userViewModel.user?.allergies ?? "",
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .allergies
                            navigateToAppleHealthTypePage = true
                        }
                    )
                } header: {
                    Text("About")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                }
                SupportSectionView()
                UserDetailRowView(label: "Log Out", onRowTap: logOut)
                    .buttonStyle(BorderlessButtonStyle())
                UserDetailRowView(
                    label: "Delete Profile",
                    labelColor: Color(hex: "#FF3B2F"),
                    onRowTap: {},
                    actionMessage: "Are you sure you want to delete your profile? This action cannot be undone.",
                    actions: ["Confirm"],
                    onValueChanged: { action in
                        if action == "Confirm" {
                            Task {
                                await userViewModel.deleteUser()
                                chatViewModel.clearChatData()
//                                healthKitManager.reset()
                                if userViewModel.navigateToLoginView {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                        openLogIn = true
                                    }
                                }
                            }
                        }
                    }
                )
                .buttonStyle(BorderlessButtonStyle())
            }
            .overlay {
                if !networkMonitor.isConnected {
                    NetworkErrorLabel()
                }
            }
            .onAppear {
                if let user = userViewModel.user {
                    phoneNumber = user.phone ?? ""
                }
                isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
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
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Account")
                        .customFont(style: TypographyStyle.buttonL)
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        openUserProfile = false
                    }) {
                        Image(.closeProfile)
                            .resizable()
                            .frame(width: 36, height: 36)
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $openLogIn) {
            LoginView()
        }
        .fullScreenCover(isPresented: $navigateToAppleHealthSync, onDismiss: {
            healthKitManager.fetchAllData()
            isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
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
        })
        {
            SyncAppleHealthView(isFromProfile: true)
        }
        .fullScreenCover(isPresented: $navigateToAppleHealthTypePage) {
            if let type = typeToEdit {
                AppleHealthDetailsView(
                    user: userViewModel.user,
                    type: type,
                    onEditFinished: { value in
                        print("Edited \(type.rawValue) value: \(value)")
                    }
                )
            }
        }
        .onChange(of: typeToEdit) { newValue in
            if newValue == nil {
                navigateToAppleHealthTypePage = false
            }
        }
        .fullScreenCover(isPresented: $navigateToEditName) {
            EditNameView(user: userViewModel.user)
        }
    }
    
    private func logOut() {
        Task {
            await signOutAndNavigate()
        }
    }
    
    private func signOutAndNavigate() async {
        await AuthManager().signOut() {
            chatViewModel.clearChatData()
            healthKitManager.reset()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                openLogIn = true
            }
        }
    }
}

