//
//  UserProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import SwiftUI
import Amplify

struct UserProfile: View {
    @Environment(NetworkMonitor.self) private var networkMonitor
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @StateObject var healthKitManager = HealthKitManager.shared
    @ObservedObject var languageManager = LanguageManager.shared
    @EnvironmentObject var websiteViewModel: WebsiteViewModel
    
    @State private var selectedImage: UIImage?
    @State private var isShowingPhotoPicker = false
    @State private var openLogIn = false
    @State private var navigateToEditName = false
    @State private var isHealthDataAuthorized = false
    @State private var activePicker: PickerType? = nil
    @State private var navigateToAppleHealthSync = false
    @State private var navigateToMedications = false
    @State private var showUploadMenu = false
    @State private var isShowingCamera = false
    @State private var selectedType: SelectionType? = nil
    @State private var showLogOutModal = false
    @State private var showDeleteProfileModal = false
    
    var user: UserDataModel
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                VStack {
                    UserProfileHeaderView()
                    Form {
                        Section { } header: {
                            UserAvatarInfoView(
                                selectedImage: $selectedImage,
                                isShowingPhotoPicker: $showUploadMenu,
                                user: user
                            )
                        }
                        .textCase(nil)
                        if user.accountType != .child {
                            SubscriptionRowView()
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets())
                        }
                        
                        Section {
                            UserDetailRowView(
                                label: "Name".localized,
                                value: userViewModel.user?.displayableName ?? "",
                                isNavigatable: true,
                                onRowTap: {
                                    navigateToEditName = true
                                }
                            )
                            
                            VStack {
                                BirthdayPickerView(
                                    birthday: $userViewModel.birthday,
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
                                label: "Gender".localized,
                                value: userViewModel.user?.gender ?? healthKitManager.biologicalSex,
                                isNavigatable: true
                            ) {
                                selectedType = .gender
                            }
                            
                            UserDetailRowView(
                                label: "BloodType".localized,
                                value: userViewModel.user?.bloodType ?? "",
                                isNavigatable: true
                            ) {
                                selectedType = .bloodType
                            }
                            
                            UserMetricRow(
                                label: "Height".localized,
                                value: Binding(
                                    get: {
                                        if !userViewModel.height.isEmpty {
                                            return userViewModel.height
                                        } else {
                                            return healthKitManager.height > 0 ? String(healthKitManager.height) : ""
                                        }
                                    },
                                    set: { newValue in
                                        DispatchQueue.main.async {
                                            userViewModel.height = newValue
                                        }
                                    }
                                ),
                                onDone: {
                                    if var updatedUser = userViewModel.user {
                                        let normalizedHeight = userViewModel.height.replacingOccurrences(of: ",", with: ".")
                                        updatedUser.height = normalizedHeight
                                        Task { await userViewModel.updateUser(user: updatedUser) }
                                    }
                                }
                            )
                            
                            UserMetricRow(
                                label: "Weight".localized,
                                value: Binding(
                                    get: {
                                        if !userViewModel.weight.isEmpty {
                                            return userViewModel.weight
                                        } else {
                                            return healthKitManager.weight > 0 ? String(healthKitManager.weight) : ""
                                        }
                                    },
                                    set: { newValue in
                                        DispatchQueue.main.async {
                                            userViewModel.weight = newValue
                                        }
                                    }
                                ),
                                onDone: {
                                    if var updatedUser = userViewModel.user {
                                        let normalizedWeight = userViewModel.weight.replacingOccurrences(of: ",", with: ".")
                                        updatedUser.weight = normalizedWeight
                                        Task { await userViewModel.updateUser(user: updatedUser) }
                                    }
                                }
                            )
                            
                            UserDetailRowView(
                                label: "Ethnicity".localized,
                                value: userViewModel.user?.ethnicity ?? "",
                                isNavigatable: true
                            ) {
                                selectedType = .ethnicity
                            }
                        } header: {
                            HStack {
                                Text("PersonalInformation".localized)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                Spacer()
                            }
                            .padding(.leading, -16)
                        }
                        
                        Section {
                            if user.accountType != .child {
                                UserDetailRowView(
                                    label: "Smoking".localized,
                                    value: userViewModel.user?.smoking ?? "",
                                    isNavigatable: true
                                ) {
                                    selectedType = .smoking
                                }
                                
                                UserDetailRowView(
                                    label: "AlcoholConsumption".localized,
                                    value: userViewModel.user?.alcohol ?? "",
                                    isNavigatable: true
                                ) {
                                    selectedType = .alcohol
                                }
                            }
                            
                            UserDetailRowView(
                                label: "Sleep".localized,
                                value: userViewModel.user?.sleep ?? "",
                                isNavigatable: true
                            ) {
                                selectedType = .sleep
                            }
                            
                            UserDetailRowView(
                                label: "ActivityLevel".localized,
                                value: userViewModel.user?.activity ?? "",
                                isNavigatable: true
                            ) {
                                selectedType = .activity
                            }
                            
                            UserDetailRowView(
                                label: "Conditions".localized,
                                value: userViewModel.user?.medicalConditions ?? "",
                                isNavigatable: true,
                                onRowTap: {
                                    selectedType = .conditions
                                }
                            )
                            
                            UserDetailRowView(
                                label: "Medications".localized,
                                value: userViewModel.user?.medications ?? "",
                                isNavigatable: true,
                                onRowTap: {
                                    navigateToMedications = true
                                }
                            )
                            
                            UserDetailRowView(
                                label: "Allergies".localized,
                                value: userViewModel.user?.allergies ?? "",
                                isNavigatable: true,
                                onRowTap: {
                                    selectedType = .allergies
                                }
                            )
                        } header: {
                            HStack {
                                Text("HealthAndMedicalDetails".localized)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                Spacer()
                            }
                            .padding(.leading, -16)
                        }
                        if user.accountType != .child {
                            Section {
                                UserDetailRowView(
                                    label: "AppleHealth".localized,
                                    value: (healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) ? "Connected".localized : "NotConnected".localized,
                                    valueColor: (healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) ? .green : .red,
                                    isNavigatable: !(healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)),
                                    onRowTap: {
                                        if !(healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) {
                                            navigateToAppleHealthSync = true
                                        }
                                    }
                                )
                                UserDetailRowView(
                                    label: SelectionType.language.localizedTitle,
                                    value: LanguageManager.shared.displayLanguage(languageManager.currentLanguage),
                                    isNavigatable: true
                                ) {
                                    selectedType = .language
                                }
                                
                                
                            } header: {
                                HStack {
                                    Text("Settings".localized)
                                        .customFont(style: TypographyStyle.bodyLRegular)
                                    Spacer()
                                }
                                .padding(.leading, -16)
                            }
                        }
                        
                        SupportSectionView()
                            .environmentObject(websiteViewModel)
                        if user.accountType != .child {
                            UserDetailRowView(label: "LogOut".localized, onRowTap: logOutTapped)
                                .buttonStyle(BorderlessButtonStyle())
                                .confirmationDialog(
                                    "LogOutConfirmationTitle".localized,
                                    isPresented: $showLogOutModal,
                                    titleVisibility: .visible
                                ) {
                                    Button("LogOutButton".localized, role: .destructive) {
                                        confirmLogOut()
                                    }
                                    Button("CancelButton".localized, role: .cancel) { }
                                }
                        }
                        UserDetailRowView(
                            label: "DeleteProfile".localized,
                            labelColor: Color(hex: "#FF3B2F"),
                            onRowTap: deleteProfileTapped
                        )
                        .buttonStyle(BorderlessButtonStyle())
                        .confirmationDialog(
                            "DeleteProfileMessage".localized,
                            isPresented: $showDeleteProfileModal,
                            titleVisibility: .visible
                        ) {
                            Button("Confirm".localized, role: .destructive) {
                                confirmDeleteProfile()
                            }
                            Button("Cancel".localized, role: .cancel) { }
                        }
                        
                        Section {
                            ProfileVersionView()
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets())
                        }
                    }
                }
                .background(Color(.systemGroupedBackground))
                
                if showUploadMenu {
                    VStack(spacing: 0) {
                        MedicationMenuRowView(title: "AttachPhotos".localized, imageName: "ic_add_photo") {
                            showUploadMenu = false
                            isShowingPhotoPicker = true
                        }
                        Divider()
                        MedicationMenuRowView(title: "TakePhoto".localized, imageName: "ic_camera") {
                            showUploadMenu = false
                            isShowingCamera = true
                        }
                        if selectedImage != nil || user.avatar != nil {
                            Divider()
                            
                            MedicationMenuRowView(
                                title: "RemovePhoto".localized,
                                imageName: "ic_trash_red",
                                action: {
                                    selectedImage = nil
                                    showUploadMenu = false
                                    Task {
                                        await userViewModel.removeUserAvatar()
                                    }
                                },
                                titleColor: .backgroundRed
                            )
                        }
                    }
                    .frame(width: 250)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(radius: 8)
                    .padding(.top, 180)
                }
                
            }
            .overlay {
                if !networkMonitor.isConnected {
                    NetworkErrorLabel()
                }
            }
            .onAppear {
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
                userViewModel.height = userViewModel.user?.height ?? String(healthKitManager.height)
                userViewModel.weight = userViewModel.user?.weight ?? String(healthKitManager.weight)
            }
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(isPresented: $openLogIn) {
                LoginView()
            }
            .navigationDestination(isPresented: $navigateToAppleHealthSync) {
                SyncAppleHealthView(isFromProfile: true) { didConnect in
                    if didConnect {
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
                    }
                }
            }
            .sheet(isPresented: $isShowingPhotoPicker) {
                PhotoPicker(selectedImage: $selectedImage)
                    .edgesIgnoringSafeArea(.all)
            }
            .sheet(isPresented: $isShowingCamera) {
                ImagePicker(sourceType: .camera) { image in
                    selectedImage = image
                }
                .edgesIgnoringSafeArea(.all)
            }
            .sheet(isPresented: $websiteViewModel.isShowingSheet) {
                if let url = websiteViewModel.selectedURL {
                    SafariSheetView(url: url)
                }
            }
            .navigationDestination(isPresented: $navigateToEditName) {
                EditNameView()
                    .presentationDragIndicator(.visible)
            }
            .navigationDestination(item: $selectedType) { type in
                EditUserProfileView(
                    selectionType: type,
                    initialValue: type == .language ? LanguageManager.shared.displayLanguage(userViewModel.user?.language ?? "") : userViewModel.user?.value(for: type)
                ) { selectedValue in
                    Task {
                        await userViewModel.updateUserProfile(for: type, value: selectedValue)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToMedications) {
                MedicationsView()
            }
        }
    }
    
    private func logOutTapped() {
        showLogOutModal = true
    }
    
    private func confirmLogOut() {
        Task {
            await signOutAndNavigate()
        }
    }
    
    private func signOutAndNavigate() async {
        await AuthManager().signOut() {
            chatViewModel.clearChatData()
            healthKitManager.reset()
            userViewModel.isProfileComplete = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                openLogIn = true
            }
        }
    }
    
    private func deleteProfileTapped() {
        showDeleteProfileModal = true
    }
    
    private func confirmDeleteProfile() {
        Task { @MainActor in
            let amplifyUser = user.toAmplifyUser()
            if user.accountType == .child {
                await userViewModel.deleteChildUser(user: amplifyUser)
                if let mainAccount = userViewModel.associatedAccounts.first(where: { $0.accountType == .main }) {
                    userViewModel.switchAccount(selectedAccount: mainAccount)
                    
                    if let userID = userViewModel.activeAccount?.id {
                        await userViewModel.fetchUserByID(userID)
                        
                        await MainActor.run {
                            chatViewModel.clearChatData()
                            chatViewModel.stopListening()
                        }
                        await chatViewModel.getChatByUserID(userID)
                        if let chat = chatViewModel.chat {
                            await chatViewModel.fetchMessagesForChat(chatId: chat.id)
                            await MainActor.run {
                                chatViewModel.startListening()
                            }
                        }
                    }
                }
                userViewModel.openUserProfile = false
                chatViewModel.showMenu = false
            } else {
                await userViewModel.deleteMainUser()
                await AuthManager().signOut() {
                    chatViewModel.clearChatData()
                    healthKitManager.reset()
                    userViewModel.clearUserData()
                    userViewModel.isProfileComplete = false
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    openLogIn = true
                }
            }
        }
    }
}
