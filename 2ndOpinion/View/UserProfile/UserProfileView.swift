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
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var navigationManager: NavigationManager
    
    @State private var openLogIn = false
    @State private var navigateToEditName = false
    @State private var activePicker: PickerType? = nil
    @State private var navigateToMedications = false
    @State private var selectedType: SelectionType? = nil
    @State private var isBirthdayPickerVisible: Bool = false
    @FocusState private var editingUserMetric: UserMetricField?
    @State private var heightSnapshot: String = ""
    @State private var weightSnapshot: String = ""
    @Namespace private var accountOverlayNamespace
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                ScrollView {
                    ZStack(alignment: .top) {
                        VStack(alignment: .leading) {
                            Text("Health Profile".localized)
                                .font(.system(size: 32, weight: .bold))
                                .padding(.leading)
                                .padding(.top, 86)
                            
                            UniversalSectionView {
                                UniversalRowView(title: "Name".localized, subtitle: userViewModel.user?.displayableName ?? "title_not_set".localized, showImage: true, leadingImage: .contextMenuEdit) {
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
                                        leadingImage: .userDateBR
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
                                        isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                                        leadingImage: .userDateBR
                                    )
                                    .padding(.horizontal, 16)
                                    .animation(.easeInOut, value: isPickerVisible)
                                }
                                
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Gender".localized, subtitle: userViewModel.user?.gender ?? "title_not_set".localized, showImage: true, leadingImage: .userGender) {
                                    selectedType = .gender
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "BloodType".localized, subtitle: userViewModel.user?.bloodType ?? "title_not_set".localized, showImage: true, leadingImage: .userBlood) {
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
                                        heightSnapshot = userViewModel.user?.height ?? ""
                                        DispatchQueue.main.async { editingUserMetric = .height }
                                    }
                                )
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
                                        weightSnapshot = userViewModel.user?.weight ?? ""
                                        DispatchQueue.main.async { editingUserMetric = .weight }
                                    }
                                )
                                .padding(.horizontal, 16)
                                .frame(height: 44)
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Ethnicity".localized, subtitle: userViewModel.user?.ethnicity ?? "title_not_set".localized, showImage: true, leadingImage: .calendarMr) {
                                    selectedType = .ethnicity
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                if userViewModel.user?.accountType != .child {
                                    UniversalRowView(title: "Smoking".localized, subtitle:userViewModel.user?.smoking ?? "title_not_set".localized, showImage: true, leadingImage: .userSmoking) {
                                        selectedType = .smoking
                                    }
                                    UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                    UniversalRowView(title: "AlcoholConsumption".localized, subtitle: userViewModel.user?.alcohol?.localized ?? "title_not_set".localized, showImage: true, leadingImage: .userAlcohol) {
                                        selectedType = .alcohol
                                    }
                                    UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                }
                                UniversalRowView(title: "Sleep".localized, subtitle: userViewModel.user?.sleep?.localized ?? "title_not_set".localized, showImage: true, leadingImage: .userSleep) {
                                    selectedType = .sleep
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "ActivityLevel".localized, subtitle: userViewModel.user?.activity?.localized ?? "title_not_set".localized, showImage: true, leadingImage: .userActivity) {
                                    selectedType = .activity
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Conditions".localized, subtitle: userViewModel.user?.medicalConditions?.localized ?? "title_not_set".localized, showImage: true, leadingImage: .userCondions) {
                                    selectedType = .conditions
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Medications".localized, subtitle: userViewModel.user?.medications ?? "", showImage: true, leadingImage: .userMedications) {
                                    navigateToMedications = true
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "Allergies".localized, subtitle: userViewModel.user?.allergies?.localized ?? "title_not_set".localized, showImage: true, leadingImage: .userAllergies) {
                                    selectedType = .allergies
                                }
                            }
                            Group {
                                if #available(iOS 26.0, *) {
                                    Spacer()
                                        .frame(height: 40)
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
                            await HealthKitSyncManager.shared.updateAllFromHealthKitOncePerDay(
                                healthKitManager: healthKitManager,
                                userViewModel: userViewModel
                            )
                        }
                    }
                    .fullScreenCover(isPresented: $openLogIn) {
                        LoginView(onFinish: {_ in })
                    }
                    .navigationDestination(isPresented: $navigateToEditName) {
                        EditNameView()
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
                .background(Color.background)
                UserProfileHeaderView(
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
                AccountOverlayView(
                    isShown: $navigationManager.showAccountView,
                    namespace: accountOverlayNamespace,
                    heroID: "accountOverlayHero"
                )
                    .zIndex(2)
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
}
