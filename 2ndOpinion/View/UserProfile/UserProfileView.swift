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
    @State private var showUploadMenu = false
    @State private var isShowingCamera = false
    @State private var selectedType: SelectionType?
    var user: UserDataModel
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Form {
                    Section { } header: {
                        UserProfileHeaderView(
                            selectedImage: $selectedImage,
                            isShowingPhotoPicker: $showUploadMenu,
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
                            .presentationDragIndicator(.visible)
                            .environmentObject(subscriptionViewModel)
                    }
                    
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
                            isNavigatable: true
                        ) {
                            selectedType = .gender
                        }
                        
                        UserDetailRowView(
                              label: "Blood type",
                              value: userViewModel.user?.bloodType ?? "",
                              isNavigatable: true
                          ) {
                              selectedType = .bloodType
                          }
                        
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
                            label: "Ethnicity",
                            value: userViewModel.user?.ethnicity ?? "",
                            isNavigatable: true
                        ) {
                            selectedType = .ethnicity
                        }
                    } header: {
                        HStack {
                            Text("PERSONAL INFORMATION")
                                .customFont(style: TypographyStyle.bodyLRegular)
                            Spacer()
                        }
                        .padding(.leading, -16)
                    }
                    
                    Section {
                        UserDetailRowView(
                            label: "Smoking",
                            value: userViewModel.user?.smoking ?? "",
                            isNavigatable: true
                        ) {
                            selectedType = .smoking
                        }
                        
                        UserDetailRowView(
                            label: "Alcohol Consumption",
                            value: userViewModel.user?.alcohol ?? "",
                            isNavigatable: true
                        ) {
                            selectedType = .alcohol
                        }
                        
                        UserDetailRowView(
                            label: "Sleep",
                            value: userViewModel.user?.sleep ?? "",
                            isNavigatable: true
                        ) {
                            selectedType = .sleep
                        }
                        
                        UserDetailRowView(
                            label: "Activity Level",
                            value: userViewModel.user?.activity ?? "",
                            isNavigatable: true
                        ) {
                            selectedType = .activity
                        }
                        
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
                                navigateToMedications = true
                            }
                        )
                        .navigationDestination(isPresented: $navigateToMedications) {
                            MedicationsView()
                        }
                        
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
                        HStack {
                            Text("HEATH & MEDICAL DETAILS")
                                .customFont(style: TypographyStyle.bodyLRegular)
                            Spacer()
                        }
                        .padding(.leading, -16)
                    }
                    
                    Section {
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
                    } header: {
                        HStack {
                            Text("SETTINGS")
                                .customFont(style: TypographyStyle.bodyLRegular)
                            Spacer()
                        }
                        .padding(.leading, -16)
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
                
                if showUploadMenu {
                    VStack(spacing: 0) {
                        MedicationMenuRowView(title: "Attach photos", imageName: "ic_add_photo") {
                            showUploadMenu = false
                            isShowingPhotoPicker = true
                        }
                        
                        Divider()
                        
                        MedicationMenuRowView(title: "Take photo", imageName: "ic_camera") {
                            showUploadMenu = false
                            isShowingCamera = true
                        }
                        if selectedImage != nil || user.avatar != nil {
                            Divider()
                            
                            MedicationMenuRowView(title: "Remove photo", imageName: "ic_trash_red",
                                action: {
                                    selectedImage = nil
                                    showUploadMenu = false
                                    Task {
                                        await userViewModel.removeUserAvatar()
                                    }
                                },
                                titleColor: .red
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
        .fullScreenCover(isPresented: $navigateToAppleHealthSync) {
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
        .sheet(isPresented: $navigateToAppleHealthTypePage) {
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
        .sheet(isPresented: $navigateToEditName) {
            EditNameView(user: userViewModel.user)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedType) { type in
            EditUserProfifeView(selectionType: type) { selectedValue in
                updateUser(for: type, value: selectedValue)
            }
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
    
    func updateUser(for type: SelectionType, value: String) {
        Task {
            guard let updatedUser = userViewModel.user else { return }

            switch type {
            case .smoking: updatedUser.smoking = value
            case .alcohol: updatedUser.alcohol = value
            case .sleep: updatedUser.sleep = value
            case .activity: updatedUser.activity = value
            case .gender: updatedUser.gender = value
            case .bloodType: updatedUser.bloodType = value
            case .ethnicity: updatedUser.ethnicity = value
            }

            await userViewModel.updateUser(user: updatedUser)
        }
    }
}
