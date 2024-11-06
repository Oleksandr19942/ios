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
    
    @EnvironmentObject var userViewModel: UserViewModel
    @StateObject var healthKitManager = HealthKitManager.shared
    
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
    
    @State private var isWeightPickerVisible: Bool = false
    @State private var isHeightPickerVisible: Bool = false
    @State private var isBirthdayPickerVisible: Bool = false
    
    //Hardcoded value as for now to extend it in future
    private let isPremiumUser: Bool = false
    private let converter = UnitConverter()
    var user: User
    
    var body: some View {
        NavigationStack {
            List {
                Section { } header: {
                    UserProfileHeaderView(
                        selectedImage: $selectedImage,
                        isShowingPhotoPicker: $isShowingPhotoPicker,
                        user: user,
                        onAvatarChanged: {
                            avatar in
                            let avatarString = avatar?.toPngString()
                            //                            userViewModel.user.update(avatar: avatarString)
                            //                            saveUser(healthData.user)
                        }
                    )
                }
                .textCase(nil)
                
                UserDetailSectionView(
                    isPremiumUser: isPremiumUser,
                    phoneNumber: $phoneNumber,
                    user: user,
                    saveUser: { updatedUser in
                        //                        userViewModel.updatePhoneNumber(userViewModel.phone ?? "")
                        //                        saveUser(healthData.user)
                    }
                )
                .listSectionSpacing(16)
                
                UserDetailRowView(
                    label: "Apple Health",
                    value: healthKitManager.isHealthDataAuthorized() ? "Connected" : "Not Connected",
                    valueColor: healthKitManager.isHealthDataAuthorized() ? .green : .red
                )
                
                Section {
                    UserDetailRowView(
                        label: "Name",
                        value: user.displayName ?? "",
                        isNavigatable: true,
                        onRowTap: {
                            navigateToEditName = true
                        }
                    )
                    
                    BirthdayPickerView(
                        birthday: $birthday,
                        isPickerVisible: $isBirthdayPickerVisible,
                        user: user,
                        saveUser: {
//                            if var updatedUser = userViewModel.user {
//                                updatedUser.birthday = birthday
//                                Task {
//                                    await userViewModel.updateUser(userData: updatedUser)
//                                }
//                            }
                        },
                        healthKitDateOfBirth: healthKitManager.dateOfBirth,
                        isHealthDataAuthorized: isHealthDataAuthorized,
                        sixteenYearsAgo: Date()
                    )
                    
                    UserDetailRowView(
                        label: "Gender",
                        value: user.gender ?? healthKitManager.biologicalSex,
                        isNavigatable: true,
                        actionTitle: "Gender",
                        actionMessage: "Select your gender assigned at birth.",
                        actions: ["Male", "Female", "Prefer not to say"],
                        onValueChanged: { newValue in
                            var updatedUser = user
                            updatedUser.gender = newValue
                            Task {
//                                await userViewModel.updateUser(userData: updatedUser)
                            }
                        }
                    )
                    
                    HeightPickerView(
                        height: $height,
                        isPickerVisible: $isHeightPickerVisible,
                        user: user,
                        saveUser: {_ in },
                        healthKitHeight: Double(healthKitManager.height)
                    )
                    
                    WeightPickerView(
                        weight: $temporaryWeight,
                        isPickerVisible: $isWeightPickerVisible,
                        user: user,
                        saveUser: { /*healthData.user.update(weight: String(temporaryWeight)); self.saveUser(healthData.user) */},
                        healthKitWeight: Double(healthKitManager.weight)
                    )
                    
                    UserDetailRowView(
                        label: "Smoking",
                        value: user.smoking ?? "",
                        isNavigatable: true,
                        actionTitle: "Smoking",
                        actionMessage: "Select smoking status",
                        actions: ["Non-smoker", "Smoker", "Former smoker"],
                        onValueChanged: {_ in
                            //                            text in
                            //                            healthData.user.update(smoking: text)
                            //                            saveUser(healthData.user)
                        }
                    )
                    
                    UserDetailRowView(
                        label: "Alcohol Consumption",
                        value: user.alcohol ?? "" /*"?? $healthKitManager.alcoholConsumptionType.rawValue"*/,
                        isNavigatable: true,
                        actionTitle: "Alcohol Consumption",
                        actionMessage: "Select alcohol consumption frequency",
                        actions: ["Never", "Occasionally", "Socially", "Regularly", "Heavy"],
                        onValueChanged: {_ in
                            //                            text in
                            //                            healthData.user.update(alcohol: text)
                            //                            saveUser(healthData.user)
                        }
                    )
                    
                    UserDetailRowView(
                        label: "Activity Level",
                        value: user.activity ?? ""/*userViewModel.activityType.rawValue*/,
                        isNavigatable: true,
                        actionTitle: "Activity Level",
                        actionMessage: "Select activity level",
                        actions: ["Sedentary", "Active", "Very active"],
                        onValueChanged: {_ in
                            //                            text in
                            //                            healthData.user.update(activity: text)
                            //                            saveUser(healthData.user)
                        }
                    )
                    .buttonStyle(BorderlessButtonStyle())
                    
                    UserDetailRowView(
                        label: "Conditions",
                        value: user.medicalConditions ?? "",
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .conditions
                            navigateToAppleHealthTypePage = true
                        },
                        shouldTruncate: true
                    )
                    
                    UserDetailRowView(
                        label: "Medications",
                        value: user.medications ?? "",
                        isNavigatable: true,
                        onRowTap: {
                            typeToEdit = .medications
                            navigateToAppleHealthTypePage = true
                        },
                        shouldTruncate: true
                    )
                    
                    UserDetailRowView(
                        label: "Allergies",
                        value: user.allergies ?? "" ,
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
                if let user = userViewModel.user {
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
        .fullScreenCover(isPresented: $openLogIn) {
            LoginView()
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

