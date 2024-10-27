//
//  UserProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import SwiftUI
import SwiftData

struct UserProfile: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var viewContext
    
    var user: UserModelData?
    
    @StateObject var healthKitManager = HealthKitManager.shared
    @ObservedObject var viewModel = SecondOpinionApp().viewModel
    
    @State private var selectedImage: UIImage?
    @State private var isShowingPhotoPicker = false
    @State private var openLogIn = false
    
    @State private var birthday: Date?
    @State private var height: String = ""
    @State private var phoneNumber: String = ""
    @State private var temporaryWeight: String = ""
    
    @State private var typeToEdit: AppleHealthType? = nil
    @State private var navigateToAppleHealthTypePage = false
    @State private var navigateToEditName = false
    
    @State private var isWeightPickerVisible: Bool = false
    @State private var isHeightPickerVisible: Bool = false
    @State private var isBirthdayPickerVisible: Bool = false
    
    //Hardcoded value as for now to extend it in future
    private let isPremiumUser: Bool = false
    private let converter = UnitConverter()
    
    var body: some View {
        NavigationStack {
            var healthData = UserHealthData(user: user, healthKitManager: healthKitManager)
            List {
                Section { } header: {
                    UserProfileHeaderView(
                        selectedImage: $selectedImage,
                        isShowingPhotoPicker: $isShowingPhotoPicker,
                        user: healthData.user,
                        onAvatarChanged: { avatar in
                            let avatarString = avatar?.toPngString()
                            healthData.user.update(avatar: avatarString)
                            saveUser(healthData.user)
                        }
                    )
                }
                .textCase(nil)
                
                UserDetailSectionView(
                    isPremiumUser: isPremiumUser,
                    phoneNumber: $phoneNumber,
                    user: healthData.user,
                    saveUser: { updatedUser in
                        healthData.updatePhoneNumber(updatedUser.phone ?? "")
                        saveUser(healthData.user)
                    }
                )
                .listSectionSpacing(16)
                
                UserDetailRowView(
                    label: "Apple Health",
                    value: healthData.isHealthDataAuthorized ? "Connected" : "Not Connected",
                    valueColor: healthData.isHealthDataAuthorized ? .green : .red
                )
                
                Section {
                    UserDetailRowView(
                        label: "Name",
                        value: healthData.user.getFullName(),
                        isNavigatable: true,
                        onRowTap: {
                            navigateToEditName = true
                        }
                    )
                    
                    BirthdayPickerView(
                        birthday: $birthday,
                        isPickerVisible: $isBirthdayPickerVisible,
                        user: healthData.user,
                        saveUser: {
                            if let birthday = birthday {
                                healthData.user.update(birthday: birthday)
                            }
                            self.saveUser(healthData.user)
                        },
                        healthKitDateOfBirth: healthKitManager.dateOfBirth,
                        isHealthDataAuthorized: healthData.isHealthDataAuthorized,
                        sixteenYearsAgo: healthData.sixteenYearsAgo
                    )
                    
                    UserDetailRowView(
                        label: "Gender",
                        value: healthData.user.gender ?? (healthData.isHealthDataAuthorized ? healthKitManager.biologicalSex : ""),
                        isNavigatable: true,
                        actionTitle: "Gender",
                        actionMessage: "Select your gender assigned at birth.",
                        actions: ["Male", "Female", "Prefer not to say"],
                        onValueChanged: { text in
                            healthData.user.update(gender: text)
                            saveUser(healthData.user)
                        }
                    )
                    
                    HeightPickerView(
                        height: $height,
                        isPickerVisible: $isHeightPickerVisible,
                        user:healthData.user,
                        saveUser: { healthData.user.update(height: String(height)); self.saveUser(healthData.user) },
                        healthKitHeight: Double(healthKitManager.height)
                    )
                    
                    WeightPickerView(
                        weight: $temporaryWeight,
                        isPickerVisible: $isWeightPickerVisible,
                        user: healthData.user,
                        saveUser: { healthData.user.update(weight: String(temporaryWeight)); self.saveUser(healthData.user) },
                        healthKitWeight: Double(healthKitManager.weight)
                    )
                    
                    UserDetailRowView(
                        label: "Smoking",
                        value: healthData.user.smoking ?? "",
                        isNavigatable: true,
                        actionTitle: "Smoking",
                        actionMessage: "Select smoking status",
                        actions: ["Non-smoker", "Smoker", "Former smoker"],
                        onValueChanged: { text in
                            healthData.user.update(smoking: text)
                            saveUser(healthData.user)
                        }
                    )
                    
                    UserDetailRowView(
                        label: "Alcohol Consumption",
                        value: healthData.user.alcohol ?? healthData.alcoholConsumptionType.rawValue,
                        isNavigatable: true,
                        actionTitle: "Alcohol Consumption",
                        actionMessage: "Select alcohol consumption frequency",
                        actions: ["Never", "Occasionally", "Socially", "Regularly", "Heavy"],
                        onValueChanged: { text in
                            healthData.user.update(alcohol: text)
                            saveUser(healthData.user)
                        }
                    )
                    
                    UserDetailRowView(
                        label: "Activity Level",
                        value: healthData.user.activity ?? healthData.activityType.rawValue,
                        isNavigatable: true,
                        actionTitle: "Activity Level",
                        actionMessage: "Select activity level",
                        actions: ["Sedentary", "Active", "Very active"],
                        onValueChanged: { text in
                            healthData.user.update(activity: text)
                            saveUser(healthData.user)
                        }
                    )
                    .buttonStyle(BorderlessButtonStyle())
                    
                    UserDetailRowView(
                        label: "Conditions",
                        value: healthData.medicalConditions,
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .conditions
                            navigateToAppleHealthTypePage = true
                        },
                        shouldTruncate: true
                    )
                    
                    UserDetailRowView(
                        label: "Medications",
                        value: healthData.medications,
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .medications
                            navigateToAppleHealthTypePage = true
                        },
                        shouldTruncate: true
                    )
                    
                    UserDetailRowView(
                        label: "Allergies",
                        value: healthData.allergies,
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .allergies
                            navigateToAppleHealthTypePage = true
                        },
                        shouldTruncate: true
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
            }
            .listStyle(InsetGroupedListStyle())
            .onTapGesture {
                self.hideKeyboard()
            }
            .onAppear {
                if let user = user {
                    phoneNumber = user.phone ?? ""
                }
            }
            .navigationBarItems(leading: HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image("arrow_left")
                        Text("Back")
                    }
                }
                .foregroundColor(.blue)
            })
        }
        .padding(.top, viewModel.isPlaying ? 29 : 0)
        .fullScreenCover(isPresented: $openLogIn) {
            LoginView()
        }
        .fullScreenCover(isPresented: $navigateToAppleHealthTypePage) {
            if let type = typeToEdit {
                AppleHealthDetailsView(
                    user: user,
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
            EditNameView(user: user)
        }
    }
    
    @ViewBuilder
    func profileRow(label: String, value: String, action: @escaping () -> Void = {}) -> some View {
        Button(action: {
            action()
        }) {
            HStack {
                Text(label)
                Spacer()
                Text(value)
                    .foregroundColor(.gray)
            }
        }
    }
    
    private func logOut() {
        let fetchUserDescriptor = FetchDescriptor<UserModelData>(sortBy: [SortDescriptor(\UserModelData.id)])
        //        let fetchChatDescriptor = FetchDescriptor<ChatMessage>(sortBy: [SortDescriptor(\ChatMessage.id)])
        //        let fetchSavedMessagesDescriptor = FetchDescriptor<SavedMessage>(sortBy: [SortDescriptor(\SavedMessage.id)])
        do {
            let users = try viewContext.fetch(fetchUserDescriptor)
            //            let chats = try viewContext.fetch(fetchChatDescriptor)
            //            let savedMessages = try viewContext.fetch(fetchSavedMessagesDescriptor)
            users.forEach { user in
                viewContext.delete(user)
            }
            //            chats.forEach { chat in
            //                viewContext.delete(chat)
            //            }
            //            savedMessages.forEach { message in
            //                viewContext.delete(message)
            //            }
            try viewContext.save()
            Task {
                await signOutAndNavigate()
            }
        } catch {
            fatalError("Faild to logout: \(error)")
        }
    }
    
    private func signOutAndNavigate() async {
        await AuthManager().signOut() {
            openLogIn = true
        }
    }
    
    private func saveUser(_ user: UserModelData) {
        do {
            viewContext.insert(user)
            try viewContext.save()
        } catch {
            fatalError("Faild to logout: \(error)")
        }
    }
}

#Preview {
    UserProfile()
}

