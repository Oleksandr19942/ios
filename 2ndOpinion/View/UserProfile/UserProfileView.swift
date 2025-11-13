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
    
    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack(alignment: .top) {
                    VStack(alignment: .leading) {
                        UserProfileHeaderView()
                        UserAvatarInfoView(
                            selectedImage: $selectedImage,
                            isShowingPhotoPicker: $showUploadMenu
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
                                user: userViewModel.user,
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
                            UniversalRowView(title: "BloodType".localized, subtitle: userViewModel.user?.bloodType ?? healthKitManager.bloodType, showImage: true) {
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
                                            return String(healthKitManager.height)
                                        }
                                    },
                                    set: { newValue in
                                        DispatchQueue.main.async {
                                            userViewModel.height = newValue
                                        }
                                    }
                                ),
                                unit: "cm".localized,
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
                                            return String(healthKitManager.weight) 
                                        }
                                    },
                                    set: { newValue in
                                        DispatchQueue.main.async {
                                            userViewModel.weight = newValue
                                        }
                                    }
                                ),
                                unit: "kg".localized,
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
                            if userViewModel.user?.accountType != .child {
                                UniversalRowView(title: "Smoking".localized, subtitle:userViewModel.user?.smoking ?? "title_not_set".localized, showImage: true) {
                                    selectedType = .smoking
                                }
                                UniversalDivider()
                                UniversalRowView(title: "AlcoholConsumption".localized, subtitle: userViewModel.user?.alcohol ?? healthKitManager.alcoholConsumptionType.displayString, showImage: true) {
                                    selectedType = .alcohol
                                }
                                UniversalDivider()
                            }
                            UniversalRowView(title: "Sleep".localized, subtitle: userViewModel.user?.sleep ?? healthKitManager.sleepLevel.description, showImage: true) {
                                selectedType = .sleep
                            }
                            UniversalDivider()
                            UniversalRowView(title: "ActivityLevel".localized, subtitle: userViewModel.user?.activity ?? healthKitManager.activityLevel.displayString, showImage: true) {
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
                        
                        if userViewModel.user?.accountType != .child {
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
                     
                        if userViewModel.user?.accountType == .child {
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
                        Color.black.opacity(0.001)
                            .ignoresSafeArea()
                            .onTapGesture {
                                showUploadMenu = false
                            }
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
                            if selectedImage != nil || userViewModel.user?.avatar != nil {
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
                        sleepHoursToday: healthKitManager.sleepLevel.description,
                        bloodType: healthKitManager.bloodType,
                        isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                        userViewModel: userViewModel
                    )
                    userViewModel.height = userViewModel.user?.height ?? String(healthKitManager.height)
                    userViewModel.weight = userViewModel.user?.weight ?? String(healthKitManager.weight)
                }
                .navigationBarTitleDisplayMode(.inline)
                .fullScreenCover(isPresented: $openLogIn) {
                    LoginView(onFinish: {_ in })
                }
                .navigationDestination(isPresented: $navigateToAppleHealthSync) {
                    SyncAppleHealthView(isFromProfile: true) { step in
                        if step == .accountProfile { 
                            healthKitManager.fetchAllData()
                            isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
                            HealthKitSyncManager.shared.updateAllFromHealthKit(
                                healthKitWeight: Double(healthKitManager.weight),
                                healthKitHeight: Double(healthKitManager.height),
                                healthKitDateOfBirth: healthKitManager.dateOfBirth,
                                healthKitGender: healthKitManager.biologicalSex,
                                healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
                                healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
                                sleepHoursToday: healthKitManager.sleepLevel.description,
                                bloodType: healthKitManager.bloodType,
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
                .sheet(isPresented: $navigateToEditName) {
                    EditNameView()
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
            .background(Color.background)
        }
    }
    
    private func deleteProfileTapped() {
        showDeleteProfileModal = true
    }
    
    private func confirmDeleteProfile() {
        Task { @MainActor in
            guard userViewModel.user?.accountType == .child else { return }

            guard let amplifyUser = userViewModel.user?.toAmplifyUser() else { return }
            await userViewModel.deleteChildUser(user: amplifyUser)

            guard let mainAccount = userViewModel.associatedAccounts.first(where: { $0.accountType == .main }) else { return }
            userViewModel.switchAccount(selectedAccount: mainAccount)

            guard let userID = userViewModel.activeAccount?.id else { return }
            await userViewModel.fetchUserByID(userID)

            navigationManager.showAccountView = false
            userViewModel.openUserProfile = false
            chatViewModel.clearChatData()
            chatViewModel.stopListening()
            userViewModel.stopUserSubscription()

            await chatViewModel.getChatByUserID(userID)
            if let chat = chatViewModel.chat {
                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
            }
        }
    }
}
