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
    @EnvironmentObject var appleHealthViewModel: AppleHealthViewModel
    @StateObject var healthKitManager = HealthKitService.shared
    @EnvironmentObject var navigationManager: NavigationService
    
    @State private var navigateToEditName = false
    @State private var activePicker: PickerType? = nil
    @State private var navigateToMedications = false
    @State private var selectedType: SelectionType? = nil
    @State private var isBirthdayPickerVisible: Bool = false
    @FocusState private var editingUserMetric: UserMetricField?
    @State private var heightSnapshot: String = ""
    @State private var weightSnapshot: String = ""
    @Namespace private var accountOverlayNamespace
    @State private var isEditMode = false
    @State private var initialEditSnapshot: ProfileSnapshot?
    
    private let topContentInset: CGFloat = 64
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                ScrollView {
                    ZStack(alignment: .top) {
                        VStack(alignment: .leading) {
                            Color.clear
                                .frame(height: topContentInset)

                            if !isEditMode {
                                Text("Health Profile".localized)
                                    .font(.system(size: 32, weight: .bold))
                                    .padding(.leading)
                            }
                            
                            UniversalSectionView {
                                UniversalRowView(title: "Name".localized, subtitle: userViewModel.user?.displayableName ?? "title_not_set".localized, showImage: false, leadingImage: .contextMenuEdit) {
                                    guard isEditMode else { return }
                                    navigateToEditName = true
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                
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
                                        isPickerVisible: $isBirthdayPickerVisible,
                                        alwaysShowImage: false,
                                        leadingImage: .userDateBR
                                    )
                                    .allowsHitTesting(isEditMode)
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
                                        isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                                        isNavigatable: false,
                                        leadingImage: .userDateBR
                                    )
                                    .allowsHitTesting(isEditMode)
                                    .padding(.horizontal, 16)
                                    .animation(.easeInOut, value: isPickerVisible)
                                }
                                
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Gender".localized, subtitle: userViewModel.user?.gender ?? "title_not_set".localized, showImage: false, leadingImage: .userGender) {
                                    guard isEditMode else { return }
                                    selectedType = .gender
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "BloodType".localized, subtitle: userViewModel.user?.bloodType ?? "title_not_set".localized, showImage: false, leadingImage: .userBlood) {
                                    guard isEditMode else { return }
                                    selectedType = .bloodType
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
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
                                    leadingImage: .userHeight,
                                    onBeginEditing: {
                                        guard isEditMode else { return }
                                        heightSnapshot = userViewModel.user?.height ?? ""
                                        DispatchQueue.main.async { editingUserMetric = .height }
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
                                    leadingImage: .userWeight,
                                    onBeginEditing: {
                                        guard isEditMode else { return }
                                        weightSnapshot = userViewModel.user?.weight ?? ""
                                        DispatchQueue.main.async { editingUserMetric = .weight }
                                    }
                                )
                                .allowsHitTesting(isEditMode)
                                .padding(.horizontal, 16)
                                .frame(height: 44)
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Ethnicity".localized, subtitle: userViewModel.user?.ethnicity?.localized ?? "title_not_set".localized, showImage: false, leadingImage: .calendarMr) {
                                    guard isEditMode else { return }
                                    selectedType = .ethnicity
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                if userViewModel.user?.accountType != .child {
                                    UniversalRowView(title: "Smoking".localized, subtitle: userViewModel.user?.smoking?.localized ?? "title_not_set".localized, showImage: false, leadingImage: .userSmoking) {
                                        guard isEditMode else { return }
                                        selectedType = .smoking
                                    }
                                    UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                    UniversalRowView(title: "AlcoholConsumption".localized, subtitle: userViewModel.user?.alcohol?.localized ?? "title_not_set".localized, showImage: false, leadingImage: .userAlcohol) {
                                        guard isEditMode else { return }
                                        selectedType = .alcohol
                                    }
                                    UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                }
                                UniversalRowView(title: "Sleep".localized, subtitle: userViewModel.user?.sleep?.localized ?? "title_not_set".localized, showImage: false, leadingImage: .userSleep) {
                                    guard isEditMode else { return }
                                    selectedType = .sleep
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "ActivityLevel".localized, subtitle: userViewModel.user?.activity?.localized ?? "title_not_set".localized, showImage: false, leadingImage: .userActivity) {
                                    guard isEditMode else { return }
                                    selectedType = .activity
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Conditions".localized, subtitle: userViewModel.user?.medicalConditions?.localized ?? "title_not_set".localized, showImage: true, leadingImage: .userCondions) {
                                    guard isEditMode else { return }
                                    selectedType = .conditions
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Medications".localized, subtitle: userViewModel.user?.medications ?? "", showImage: true, leadingImage: .userMedications) {
                                    guard isEditMode else { return }
                                    navigateToMedications = true
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Allergies".localized, subtitle: userViewModel.user?.allergies?.localized ?? "title_not_set".localized, showImage: true, leadingImage: .userAllergies) {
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
                            if userViewModel.user?.isConnected == true {
                                await HealthKitSyncCoordinator.shared.sync(
                                    mode: .daily,
                                    appleHealthViewModel: appleHealthViewModel,
                                    userViewModel: userViewModel
                                )
                            }
                        }
                    }
                    .navigationDestination(isPresented: $navigateToEditName) {
                        ProfileNameEditorView()
                    }
                    .navigationDestination(item: $selectedType) { type in
                        EditUserProfileView(
                            selectionType: type,
                            initialValue: userViewModel.user?.value(for: type),
                            topPadding: 8,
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
                        DispatchQueue.main.async {
                            withAnimation(.spring()) {
                                navigationManager.showAccountView = true
                            }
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
            .onChange(of: navigationManager.userProfileEditResetTrigger) { _, _ in
                guard isEditMode else { return }
                cancelEditing()
            }
            .onChange(of: isEditMode) { _, isEditing in
                navigationManager.isUserProfileDetailsFlowPresented = isEditing
                navigationManager.isUserProfileEditModeActive = isEditing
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

    private var hasProfileChanges: Bool {
        guard isEditMode, let initialEditSnapshot else { return false }
        return ProfileSnapshot(user: userViewModel.user) != initialEditSnapshot
    }

    private func beginEditMode() {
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
        isBirthdayPickerVisible = false
        activePicker = nil
        selectedType = nil
        initialEditSnapshot = nil
        withAnimation(.easeInOut(duration: 0.22)) {
            isEditMode = false
        }
    }

    private func cancelEditing() {
        if editingUserMetric != nil {
            revertCurrentMetricAndDismissKeyboard()
        }
        isBirthdayPickerVisible = false
        activePicker = nil
        selectedType = nil
        initialEditSnapshot = nil
        withAnimation(.easeInOut(duration: 0.22)) {
            isEditMode = false
        }
    }
}
