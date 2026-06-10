//
//  UserProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import SwiftUI

struct UserProfile: View {
    @Environment(NetworkMonitor.self) private var networkMonitor
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var appleHealthViewModel: AppleHealthViewModel
    @EnvironmentObject var navigationManager: NavigationService
    private var healthKitManager: HealthKitService { HealthKitService.shared }

    @State private var navigateToMedications = false
    @State private var selectedType: SelectionType? = nil
    @StateObject private var birthdayViewModel = UserProfileBirthdayViewModel()
    @StateObject private var genderViewModel = UserProfileGenderViewModel()
    @FocusState private var editingUserMetric: UserMetricField?
    @FocusState private var focusedNameField: ProfileNameField?
    @State private var heightSnapshot: String = ""
    @State private var weightSnapshot: String = ""
    @Namespace private var accountOverlayNamespace
    @State private var isEditMode = false
    @State private var initialEditSnapshot: ProfileSnapshot?
    @State private var showUploadMenu = false
    @State private var isPhotoPickerPresented = false
    @State private var isCameraPresented = false
    @State private var selectedAvatarImage: UIImage?

    private let topContentInset: CGFloat = 64
    private let avatarUploadMenuWidth: CGFloat = 238

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                ScrollView {
                    ZStack(alignment: .top) {
                        VStack(alignment: .leading) {
                            Color.clear
                                .frame(height: topContentInset)

                            UserAvatarInfoView(
                                isEditMode: isEditMode,
                                isUploadMenuPresented: $showUploadMenu,
                                isPhotoPickerPresented: $isPhotoPickerPresented,
                                isCameraPresented: $isCameraPresented,
                                selectedImage: $selectedAvatarImage
                            )

                            if isEditMode {
                                ProfileNameCard(
                                    firstName: $userViewModel.firstName,
                                    lastName: $userViewModel.lastName,
                                    focusedField: $focusedNameField
                                )
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }

                            SettingsSectionGroup(title: "General Information") {
                                UniversalRowView(
                                    title: "DateOfBirth".localized,
                                    subtitle: birthdayDisplayText,
                                    showImage: isEditMode,
                                    leadingImage: .userDateBR
                                ) {
                                    guard isEditMode else { return }
                                    focusedNameField = nil
                                    birthdayViewModel.toggleBirthdayPicker(
                                        userViewModel: userViewModel,
                                        isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                                        healthKitDateOfBirth: healthKitManager.dateOfBirth
                                    )
                                }
                                .allowsHitTesting(isEditMode)

                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(
                                    title: "Gender".localized,
                                    subtitle: genderDisplayText,
                                    showImage: isEditMode,
                                    leadingImage: .userGender
                                ) {
                                    guard isEditMode else { return }
                                    focusedNameField = nil
                                    genderViewModel.showGenderPicker(userViewModel: userViewModel)
                                }
                                .allowsHitTesting(isEditMode)
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "BloodType".localized, subtitle: userViewModel.user?.bloodType ?? "title_not_set".localized, showImage: isEditMode, leadingImage: .userBlood) {
                                    guard isEditMode else { return }
                                    selectedType = .bloodType
                                }
                            }

                            SettingsSectionGroup(title: "Body Metrics") {
                                UserMetricRow(
                                    label: "Height".localized,
                                    value: Binding(
                                        get: {
                                            let raw = userViewModel.user?.height ?? ""
                                            return raw.split(separator: " ", maxSplits: 1).first.map(String.init) ?? raw
                                        },
                                        set: { newValue in
                                            if var user = userViewModel.user {
                                                user.height = newValue
                                                userViewModel.user = user
                                            }
                                        }
                                    ),
                                    unit: "cm".localized,
                                    editingMetric: $editingUserMetric,
                                    thisField: .height,
                                    leadingImage: .userHeight,
                                    showImage: isEditMode,
                                    onBeginEditing: {
                                        guard isEditMode else { return }
                                        heightSnapshot = userViewModel.user?.height ?? ""
                                        editingUserMetric = .height
                                    }
                                )
                                .allowsHitTesting(isEditMode)
                                .padding(.horizontal, 16)
                                .frame(height: 44)
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UserMetricRow(
                                    label: "Weight".localized,
                                    value: Binding(
                                        get: {
                                            let raw = userViewModel.user?.weight ?? ""
                                            return raw.split(separator: " ", maxSplits: 1).first.map(String.init) ?? raw
                                        },
                                        set: { newValue in
                                            if var user = userViewModel.user {
                                                user.weight = newValue
                                                userViewModel.user = user
                                            }
                                        }
                                    ),
                                    unit: "kg".localized,
                                    editingMetric: $editingUserMetric,
                                    thisField: .weight,
                                    leadingImage: .userWeight,
                                    showImage: isEditMode,
                                    onBeginEditing: {
                                        guard isEditMode else { return }
                                        weightSnapshot = userViewModel.user?.weight ?? ""
                                        editingUserMetric = .weight
                                    }
                                )
                                .allowsHitTesting(isEditMode)
                                .padding(.horizontal, 16)
                                .frame(height: 44)
                            }

                            SettingsSectionGroup(title: "Lifestyle Habits") {
                                if userViewModel.user?.accountType != .child {
                                    UniversalRowView(title: "Smoking".localized, subtitle: userViewModel.user?.smoking?.localized ?? "title_not_set".localized, showImage: isEditMode, leadingImage: .userSmoking) {
                                        guard isEditMode else { return }
                                        selectedType = .smoking
                                    }
                                    UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                    UniversalRowView(title: "AlcoholConsumption".localized, subtitle: userViewModel.user?.alcohol?.localized ?? "title_not_set".localized, showImage: isEditMode, leadingImage: .userAlcohol) {
                                        guard isEditMode else { return }
                                        selectedType = .alcohol
                                    }
                                    UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                }
                                UniversalRowView(title: "Sleep".localized, subtitle: userViewModel.user?.sleep?.localized ?? "title_not_set".localized, showImage: isEditMode, leadingImage: .userSleep) {
                                    guard isEditMode else { return }
                                    selectedType = .sleep
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "ActivityLevel".localized, subtitle: userViewModel.user?.activity?.localized ?? "title_not_set".localized, showImage: isEditMode, leadingImage: .userActivity) {
                                    guard isEditMode else { return }
                                    selectedType = .activity
                                }
                            }

                            SettingsSectionGroup(title: "Medical Information") {
                                UniversalRowView(title: "Conditions".localized, subtitle: userViewModel.user?.medicalConditions?.localized ?? "title_not_set".localized, showImage: isEditMode, leadingImage: .userCondions) {
                                    guard isEditMode else { return }
                                    selectedType = .conditions
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Medications".localized, subtitle: userViewModel.user?.medications ?? "", showImage: isEditMode, leadingImage: .userMedications) {
                                    guard isEditMode else { return }
                                    navigateToMedications = true
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Allergies".localized, subtitle: userViewModel.user?.allergies?.localized ?? "title_not_set".localized, showImage: isEditMode, leadingImage: .userAllergies) {
                                    guard isEditMode else { return }
                                    selectedType = .allergies
                                }
                            }

                            Group {
                                if #available(iOS 26.0, *) {
                                    Spacer()
                                        .frame(height: 80)
                                } else {
                                    Spacer()
                                        .frame(height: 120)
                                }
                            }
                        }
                    }
                    .overlay {
                        if !networkMonitor.isConnected {
                            NetworkErrorLabel()
                        }
                    }
                    .overlay {
                        if editingUserMetric != nil || focusedNameField != nil {
                            Color.clear
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if editingUserMetric != nil {
                                        revertCurrentMetricAndDismissKeyboard()
                                    }
                                    focusedNameField = nil
                                }
                        }
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .onAppear {
                        Task {
                            if userViewModel.user?.isConnected == true {
                                await HealthKitSyncCoordinator.shared.sync(
                                    mode: .daily,
                                    appleHealthViewModel: appleHealthViewModel,
                                    userViewModel: userViewModel
                                )
                            }
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .animation(.easeInOut(duration: 0.22), value: isEditMode)
                .background(Color.background)
                UserProfileHeaderView(
                    isEditing: isEditMode,
                    hasProfileChanges: hasProfileChanges,
                    onEditTap: {
                        beginEditMode()
                    },
                    onCloseEditTap: {
                        cancelEditing()
                    },
                    onFinishEditTap: {
                        finishEditing()
                    },
                    onSettingsTap: {
                    },
                    onAccountTap: {
                        withAnimation(.spring()) {
                            navigationManager.showAccountView = true
                        }
                    },
                    accountOverlayNamespace: accountOverlayNamespace,
                    accountOverlayHeroID: "accountOverlayHero"
                )
                .background(alignment: .top) {
                    DirectionalBlurView(edge: .top)
                        .frame(height: UIApplication.topSafeAreaInset + 84)
                        .offset(y: -UIApplication.topSafeAreaInset)
                }
                .zIndex(1)
            }
            .navigationDestination(item: $selectedType) { type in
                EditUserProfileView(
                    selectionType: type,
                    initialValue: userViewModel.user?.value(for: type),
                    topPadding: 8
                ) { selectedValue in
                    Task {
                        await userViewModel.updateUserProfile(for: type, value: selectedValue)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToMedications) {
                MedicationsView()
            }
            .onChange(of: navigationManager.userProfileEditResetTrigger) { _, _ in
                guard isEditMode else { return }
                cancelEditing()
            }
            .onChange(of: isEditMode) { _, isEditing in
                navigationManager.isUserProfileDetailsFlowPresented = isEditing
                navigationManager.isUserProfileEditModeActive = isEditing
            }
            .onChange(of: selectedType) { _, newType in
                guard isEditMode, newType == nil else { return }
                navigationManager.isUserProfileDetailsFlowPresented = true
                navigationManager.isUserProfileEditModeActive = true
            }
            .onChange(of: navigateToMedications) { _, isPresenting in
                guard isEditMode, !isPresenting else { return }
                navigationManager.isUserProfileDetailsFlowPresented = true
                navigationManager.isUserProfileEditModeActive = true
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
                    .glassCardStyle(cornerRadius: 22, shadow: .bottom)
                    .padding(.horizontal, 16)
                    .padding(.bottom, {
                        if #available(iOS 26.0, *) {
                            return 16
                        } else {
                            return 86
                        }
                    }())
                }
            }
            .onAppear {
                navigationManager.isUserProfileDetailsFlowPresented = isEditMode
                navigationManager.isUserProfileEditModeActive = isEditMode
            }
            .onDisappear {
                navigationManager.isUserProfileEditModeActive = false
            }
            .overlay { birthdayPickerOverlay }
            .overlay { genderPickerOverlay }
            .overlayPreferenceValue(AvatarAnchorBoundsKey.self) { anchor in
                avatarUploadMenuOverlay(anchor: anchor)
            }
        }
    }

    @ViewBuilder
    private func avatarUploadMenuOverlay(anchor: Anchor<CGRect>?) -> some View {
        if showUploadMenu {
            GeometryReader { geometry in
                ZStack(alignment: .topLeading) {
                    Color.black.opacity(0.001)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            showUploadMenu = false
                        }

                    if let anchor {
                        let changePhotoButtonFrame = geometry[anchor]
                        AvatarPhotoMenuView(
                            hasPhoto: selectedAvatarImage != nil || userViewModel.user?.avatar != nil,
                            onGallery: {
                                showUploadMenu = false
                                isPhotoPickerPresented = true
                            },
                            onCamera: {
                                showUploadMenu = false
                                isCameraPresented = true
                            },
                            onRemove: {
                                selectedAvatarImage = nil
                                showUploadMenu = false
                                Task {
                                    await userViewModel.removeUserAvatar()
                                }
                            }
                        )
                        .frame(width: avatarUploadMenuWidth)
                        .offset(
                            x: changePhotoButtonFrame.midX - avatarUploadMenuWidth / 2,
                            y: changePhotoButtonFrame.minY
                        )
                        .zIndex(1)
                    }
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(showUploadMenu)
        }
    }

    private var birthdayPickerOverlay: some View {
        BottomOverlaySheet(
            isPresented: birthdayViewModel.isBirthdayPickerVisible,
            onDismiss: { birthdayViewModel.isBirthdayPickerVisible = false }
        ) {
            UserProfileBirthdayPickerSheet(viewModel: birthdayViewModel)
        }
    }

    private var genderPickerOverlay: some View {
        BottomOverlaySheet(
            isPresented: genderViewModel.isGenderPickerVisible,
            onDismiss: { genderViewModel.isGenderPickerVisible = false }
        ) {
            UserProfileGenderPickerSheet(
                viewModel: genderViewModel,
                currentGenderRawValue: genderViewModel.currentGenderRawValue
            )
            .id(genderViewModel.normalizedCurrentGenderRawValue ?? "none")
        }
    }

    private var birthdayDisplayText: String {
        UserProfileBirthdayViewModel.displayText(
            user: userViewModel.user,
            fallbackBirthday: userViewModel.birthday
        )
    }

    private var genderDisplayText: String {
        UserProfileGenderViewModel.displayText(for: userViewModel.user?.gender)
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

    private var hasProfileChanges: Bool {
        guard isEditMode, let initialEditSnapshot else { return false }
        let profileChanged = ProfileSnapshot(user: userViewModel.user) != initialEditSnapshot
        let hasPendingAvatarChange = selectedAvatarImage != nil
        let hasNameChanges = userViewModel.hasChanges
        let hasChanges = profileChanged || hasPendingAvatarChange || hasNameChanges

        if hasNameChanges && !userViewModel.isFormValid {
            return false
        }
        return hasChanges
    }

    private func beginEditMode() {
        userViewModel.loadUserData()
        initialEditSnapshot = ProfileSnapshot(user: userViewModel.user)
        withAnimation(.easeInOut(duration: 0.22)) {
            isEditMode = true
        }
    }

    private func finishEditing() {
        guard hasProfileChanges else { return }

        if editingUserMetric != nil {
            saveCurrentMetricAndDismissKeyboard()
        }
        focusedNameField = nil
        birthdayViewModel.isBirthdayPickerVisible = false
        genderViewModel.isGenderPickerVisible = false
        showUploadMenu = false
        selectedAvatarImage = nil
        selectedType = nil

        if userViewModel.hasChanges {
            guard userViewModel.applyNameChangesToUser() else { return }
            userViewModel.saveUserInBackground()
        }

        initialEditSnapshot = nil
        withAnimation(.easeInOut(duration: 0.22)) {
            isEditMode = false
        }
    }

    private func cancelEditing() {
        if editingUserMetric != nil {
            revertCurrentMetricAndDismissKeyboard()
        }
        userViewModel.resetToTemporaryValues()
        focusedNameField = nil
        birthdayViewModel.isBirthdayPickerVisible = false
        genderViewModel.isGenderPickerVisible = false
        showUploadMenu = false
        selectedAvatarImage = nil
        selectedType = nil
        initialEditSnapshot = nil
        withAnimation(.easeInOut(duration: 0.22)) {
            isEditMode = false
        }
    }
}
