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
    @EnvironmentObject var navigationManager: NavigationManager
    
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
    @State private var showDeleteProfileModal = false
    
    var user: UserDataModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack(alignment: .top) {
                    VStack(alignment: .leading) {
                        UserProfileHeaderView()
                        UserAvatarInfoView(
                            selectedImage: $selectedImage,
                            isShowingPhotoPicker: $showUploadMenu,
                            user: user
                        )
                        SettingsSectionHeaderView(title:"PersonalInformation".localized)
                            .padding(.bottom, -8)
                        UniversalSectionView {
                            UniversalRowView(title: "Name".localized, subtitle: userViewModel.user?.displayableName ?? "title_not_set".localized, showImage: true) {
                                navigateToEditName = true
                            }
                            UniversalDivider()
                            let isPickerVisible = activePicker == .birthday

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
                            .padding(.horizontal, 16)
                            .animation(.easeInOut, value: isPickerVisible)

                            UniversalDivider()
                            UniversalRowView(title: "Gender".localized, subtitle: userViewModel.user?.gender ?? healthKitManager.biologicalSex ?? "title_not_set".localized, showImage: true) {
                                selectedType = .gender
                            }
                            UniversalDivider()
                            UniversalRowView(title: "BloodType".localized, subtitle: userViewModel.user?.bloodType ?? "title_not_set".localized, showImage: true) {
                                selectedType = .bloodType
                            }
                            UniversalDivider()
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
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            UniversalDivider()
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
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            UniversalDivider()
                            UniversalRowView(title: "Ethnicity".localized, subtitle: userViewModel.user?.ethnicity ?? "title_not_set".localized, showImage: true) {
                                selectedType = .ethnicity
                            }
                        }

                        SettingsSectionHeaderView(title:"HealthAndMedicalDetails".localized)
                            .padding(.bottom, -8)
                        UniversalSectionView {
                            if user.accountType != .child {
                                UniversalRowView(title: "Smoking".localized, subtitle:userViewModel.user?.smoking ?? "title_not_set".localized, showImage: true) {
                                    selectedType = .smoking
                                }
                                UniversalDivider()
                                UniversalRowView(title: "AlcoholConsumption".localized, subtitle: userViewModel.user?.alcohol ?? "title_not_set".localized, showImage: true) {
                                    selectedType = .alcohol
                                }
                                UniversalDivider()
                            }
                            UniversalRowView(title: "Sleep".localized, subtitle: userViewModel.user?.sleep ?? "title_not_set".localized, showImage: true) {
                                selectedType = .sleep
                            }
                            UniversalDivider()
                            UniversalRowView(title: "ActivityLevel".localized, subtitle: userViewModel.user?.activity ?? "title_not_set".localized, showImage: true) {
                                selectedType = .activity
                            }
                            UniversalDivider()
                            UniversalRowView(title: "Conditions".localized, subtitle: userViewModel.user?.medicalConditions ?? "title_not_set".localized, showImage: true) {
                                selectedType = .conditions
                            }
                            UniversalDivider()
                            UniversalRowView(title: "Medications".localized, subtitle: userViewModel.user?.medications ?? "", showImage: true) {
                                navigateToMedications = true
                            }
                            UniversalDivider()
                            UniversalRowView(title: "Allergies".localized, subtitle: userViewModel.user?.allergies ?? "title_not_set".localized, showImage: true) {
                                selectedType = .allergies
                            }
                        }
                        
                        if user.accountType != .child {
                            SettingsSectionHeaderView(title: "CONNECTED_APPS".localized)
                                .padding(.bottom, -8)
                            UniversalSectionView {
                                UniversalRowView(title: "AppleHealth".localized,subtitle: (healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) ? "Connected".localized : "NotConnected".localized, subtitleColor: (healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) ? .green : .red) {
                                    if !(healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) ) {
                                        navigateToAppleHealthSync = true
                                    }
                                }
                            }
                        }
                     
                        if user.accountType == .child {
                            UniversalSectionView {
                                UniversalRowView(title: "DeleteProfile".localized, textColor:  Color(hex: "#FF3B2F")) {
                                    deleteProfileTapped()
                                }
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
                            }
                        }
                        Spacer().frame(height: 32)
                    }
                    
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
                .navigationDestination(isPresented: $navigateToEditName) {
                    EditNameView()
                        .environmentObject(userViewModel)
                        .presentationDragIndicator(.visible)
                }
                .navigationDestination(item: $selectedType) { type in
                    EditUserProfileView(
                        selectionType: type,
                        initialValue: userViewModel.user?.value(for: type)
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
                            navigationManager.showAccountView = false
                            chatViewModel.clearChatData()
                            chatViewModel.stopListening()
                            userViewModel.stopUserSubscription()
                        }
                        await chatViewModel.getChatByUserID(userID)
                        if let chat = chatViewModel.chat {
                            await chatViewModel.fetchMessagesForChat(chatId: chat.id)
                        }
                    }
                }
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
