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
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    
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
    @State private var isBirthdayPickerVisible: Bool = false
    @FocusState private var editingUserMetric: UserMetricField?
    @State private var heightSnapshot: String = ""
    @State private var weightSnapshot: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                UserProfileHeaderView()
                ScrollView {
                ZStack(alignment: .top) {
                    VStack(alignment: .leading) {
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
                            
                            if userViewModel.user?.accountType == .child {
                                ChildBirthdayPickerView(
                                    birthday: Binding(
                                        get: { userViewModel.user?.birthday ?? "title_not_set".localized},
                                        set: { newValue in
                                            DispatchQueue.main.async {
                                                guard var user = userViewModel.user else { return }
                                                user.birthday = newValue
                                                userViewModel.user = user
                                                Task {
                                                    await userViewModel.updateUser(user: user)
                                                }
                                            }
                                        }
                                    ),
                                    isPickerVisible: $isBirthdayPickerVisible
                                )
                                .animation(.default, value: isBirthdayPickerVisible)
                                .padding(.horizontal, 16)
                            }
                 
                            if userViewModel.user?.accountType != .child {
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
                                    healthKitDateOfBirth: userViewModel.user?.birthday.flatMap {
                                        let formatter = DateFormatter()
                                        formatter.dateFormat = "yyyy-MM-dd"
                                        return formatter.date(from: $0)
                                    },
                                    isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
                                )
                                .padding(.horizontal, 16)
                                .animation(.easeInOut, value: isPickerVisible)
                            }
                            
                            UniversalDivider()
                            UniversalRowView(title: "Gender".localized, subtitle: userViewModel.user?.gender ?? "title_not_set".localized, showImage: true) {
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
                                        let raw = userViewModel.user?.height ?? ""
                                        return raw.split(separator: " ", maxSplits: 1).first.map(String.init) ?? raw
                                    },
                                    set: { newValue in
                                        DispatchQueue.main.async {
                                            if var user = userViewModel.user {
                                                user.height = newValue
                                                userViewModel.user = user
                                            }
                                        }
                                    }
                                ),
                                unit: "cm".localized,
                                editingMetric: $editingUserMetric,
                                thisField: .height,
                                onBeginEditing: {
                                    heightSnapshot = userViewModel.user?.height ?? ""
                                    DispatchQueue.main.async { editingUserMetric = .height }
                                }
                            )
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            UniversalDivider()
                            UserMetricRow(
                                label: "Weight".localized,
                                value: Binding(
                                    get: {
                                        let raw = userViewModel.user?.weight ?? ""
                                        return raw.split(separator: " ", maxSplits: 1).first.map(String.init) ?? raw
                                    },
                                    set: { newValue in
                                        DispatchQueue.main.async {
                                            if var user = userViewModel.user {
                                                user.weight = newValue
                                                userViewModel.user = user
                                            }
                                        }
                                    }
                                ),
                                unit: "kg".localized,
                                editingMetric: $editingUserMetric,
                                thisField: .weight,
                                onBeginEditing: {
                                    weightSnapshot = userViewModel.user?.weight ?? ""
                                    DispatchQueue.main.async { editingUserMetric = .weight }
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
                                UniversalRowView(title: "AlcoholConsumption".localized, subtitle: userViewModel.user?.alcohol?.localized ?? "title_not_set".localized, showImage: true) {
                                    selectedType = .alcohol
                                }
                                UniversalDivider()
                            }
                            UniversalRowView(title: "Sleep".localized, subtitle: userViewModel.user?.sleep?.localized ?? "title_not_set".localized, showImage: true) {
                                selectedType = .sleep
                            }
                            UniversalDivider()
                            UniversalRowView(title: "ActivityLevel".localized, subtitle: userViewModel.user?.activity?.localized ?? "title_not_set".localized, showImage: true) {
                                selectedType = .activity
                            }
                            UniversalDivider()
                            UniversalRowView(title: "Conditions".localized, subtitle: userViewModel.user?.medicalConditions?.localized ?? "title_not_set".localized, showImage: true) {
                                selectedType = .conditions
                            }
                            UniversalDivider()
                            UniversalRowView(title: "Medications".localized, subtitle: userViewModel.user?.medications ?? "", showImage: true) {
                                navigateToMedications = true
                            }
                            UniversalDivider()
                            UniversalRowView(title: "Allergies".localized, subtitle: userViewModel.user?.allergies?.localized ?? "title_not_set".localized, showImage: true) {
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
                            UniversalDivider()
                            MedicationMenuRowView(title: "TakePhoto".localized, imageName: "ic_camera") {
                                showUploadMenu = false
                                isShowingCamera = true
                            }
                            if selectedImage != nil || userViewModel.user?.avatar != nil {
                                UniversalDivider()
                                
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
                        .padding(.top, 125)
                    }
                    
                }
                .overlay {
                    if !networkMonitor.isConnected {
                        NetworkErrorLabel()
                    }
                }
                .overlay {
                    if editingUserMetric != nil {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                revertCurrentMetricAndDismissKeyboard()
                            }
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
                .onAppear {
                    Task {
                        await HealthKitSyncManager.shared.updateAllFromHealthKitOncePerDay(
                            healthKitManager: healthKitManager,
                            userViewModel: userViewModel
                        )
                    }
                }
                .fullScreenCover(isPresented: $openLogIn) {
                    LoginView(onFinish: {_ in })
                }
                .sheet(isPresented: $navigateToAppleHealthSync) {
                    SyncAppleHealthView(
                        isFromProfile: true,
                        onProfileFinish: { didConnect in
                            if didConnect {
                                Task {
                                   await HealthKitSyncManager.shared.updateAllFromHealthKit(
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
                        }
                    )
                    .environmentObject(userViewModel)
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
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if editingUserMetric != nil {
                    Button {
                        saveCurrentMetricAndDismissKeyboard()
                    } label: {
                        Text("Done".localized)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .background(Color.grey242)
                    .foregroundStyle(Color.black.opacity(0.56))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                }
            }
        }
    }
    
    private func saveCurrentMetricAndDismissKeyboard() {
        guard let field = editingUserMetric else {
            editingUserMetric = nil
            return
        }
        let metric: UserViewModel.UserProfileMetric = field == .height ? .height : .weight
        editingUserMetric = nil
        Task { await userViewModel.saveMetricAndSync(metric) }
    }

    private func revertCurrentMetricAndDismissKeyboard() {
        let metric: UserViewModel.UserProfileMetric? = editingUserMetric.map { $0 == .height ? .height : .weight }
        userViewModel.revertMetric(metric, heightSnapshot: heightSnapshot, weightSnapshot: weightSnapshot)
        editingUserMetric = nil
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
            summeryViewModel.stopListening()
            userViewModel.stopUserSubscription()
            
            await chatViewModel.fetchChats(userID)
            if let chat = chatViewModel.chat {
                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
            }
        }
    }
}
