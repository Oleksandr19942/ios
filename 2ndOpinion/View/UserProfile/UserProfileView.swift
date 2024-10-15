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
    
    @State private var birthday = Date.now
    @State private var height: String? = nil
    @State private var weight = ""
    @State private var phoneNumber: String = ""
    
    @State private var typeToEdit = AppleHealthType.conditions
    @State private var navigateToAppleHealthTypePage = false
    @State private var navigateToEditName = false
    
    @State private var isWeightPickerVisible: Bool = false
    
    //Hardcoded value as for now to extend it in future
    private let isPremiumUser: Bool = false
    private let converter = UnitConverter()
    
    var body: some View {
        let user = user ?? UserModelData(firstName: "", lastName: "")
        let isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized()
        NavigationStack {
            List {
                Section { } header: {
                    UserProfileHeaderView(
                        selectedImage: $selectedImage,
                        isShowingPhotoPicker: $isShowingPhotoPicker,
                        user: user,
                        onAvatarChanged: { avatar in
                            let avatarString = avatar?.toPngString()
                            user.update(avatar: avatarString)
                            saveUser(user)
                        }
                    )
                }
                .textCase(nil)
                
                UserDetailSectionView(
                    isPremiumUser: isPremiumUser,
                    phoneNumber: $phoneNumber,
                    user: user,
                    saveUser: saveUser
                )
                .listSectionSpacing(16)
                
                UserDetailRowView(
                    label: "Apple Health",
                    value: isHealthDataAuthorized ? "Connected" : "Not Connected",
                    valueColor: isHealthDataAuthorized ? .green : .red
                )
                
                Section {
                    UserDetailRowView(
                        label: "Name",
                        value: user.getFullName(),
                        isNavigatable: true,
                        onRowTap: {
                            navigateToEditName = true
                        }
                    )
                    DatePicker("Date of birth", selection: $birthday, displayedComponents: .date)
                        .onChange(of: birthday) {
                            user.update(birthday: birthday)
                            saveUser(user)
                        }
                    
                    UserDetailRowView(
                        label: "Gender",
                        value: user.gender ?? (isHealthDataAuthorized ? healthKitManager.biologicalSex : ""),
                        isNavigatable: true,
                        actionTitle: "Gender",
                        actionMessage: "Select your gender assigned at birth.",
                        actions: ["Male", "Female", "Prefer not to say"],
                        onValueChanged: { text in
                            user.update(gender: text)
                            saveUser(user)
                        }
                    )
                    Picker("Height", selection: $height) {
                        ForEach(converter.generateHeightOptions(), id: \.self) { heightOption in
                            Text(heightOption).tag(heightOption as String?)
                        }
                    }
                    .accentColor(.gray)
                    .pickerStyle(MenuPickerStyle())  // Change picker style to avoid conflicts
                    .onChange(of: height) {
                        user.update(height: height)
                        saveUser(user)
                    }
                    
                    // Fixed Weight Picker
                    Picker("Weight", selection: $weight) {
                        ForEach(converter.generateWeightOptions(), id: \.self) { weightOption in
                            Text(weightOption).tag(weightOption as String?)
                        }
                    }
                    .accentColor(.gray)
                    .pickerStyle(MenuPickerStyle())  // Change picker style to avoid conflicts
                    .onChange(of: weight) {
                        user.update(weight: weight)
                        saveUser(user)
                    }
                    UserDetailRowView(
                        label: "Smoking",
                        value: user.smoking ?? "",
                        isNavigatable: true,
                        actionTitle: "Smoking",
                        actionMessage: "Select smoking status",
                        actions: ["Non-smoker", "Smoker", "Former smoker"],
                        onValueChanged: { text in
                            user.update(smoking: text)
                            saveUser(user)
                        }
                    )
                    UserDetailRowView(
                        label: "Alcohol Consumption",
                        value: user.alcohol ?? "",
                        isNavigatable: true,
                        actionTitle: "Alcohol Consumption",
                        actionMessage: "Select alcohol consumption frequency",
                        actions: ["Never", "Occasionally", "Socially", "Regularly", "Heavy"],
                        onValueChanged: { text in
                            user.update(alcohol: text)
                            saveUser(user)
                        }
                    )
                    UserDetailRowView(
                        label: "Activity Level",
                        value: user.activity ?? "",
                        isNavigatable: true,
                        actionTitle: "Activity Level",
                        actionMessage: "Select activity level",
                        actions: ["Sedentary", "Active", "Very active"],
                        onValueChanged: { text in
                            user.update(activity: text)
                            saveUser(user)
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
                        value: user.allergies ?? "",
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
                .listSectionSpacing(16)
                
                SupportSectionView()
                
                UserDetailRowView(label: "Log Out", onRowTap: logOut)
                    .buttonStyle(BorderlessButtonStyle())
            }
            .listStyle(InsetGroupedListStyle())
            .onTapGesture {
                self.hideKeyboard()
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
            AppleHealthTypePage(
                user: user,
                type: typeToEdit,
                onEditFinished: { value in
                    print(value)
                }
            )
        }
        .fullScreenCover(isPresented: $navigateToEditName) {
            EditNameView(user: user)
        }
        .onAppear {
            //TODO: fix it to get real user date of birth
            birthday = user.birthday ?? (isHealthDataAuthorized ? healthKitManager.dateOfBirth : Date.now)
            height = user.height ?? ""
            weight = user.weight ?? ""
            phoneNumber = user.phone ?? ""
        }
    }
    
    private func heightOptionsButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = []
        
        // Генеруємо кнопки з висотами
        for heightOption in converter.generateHeightOptions() {
            buttons.append(.default(Text(heightOption)) {
                height = heightOption // Оновлюємо вибране значення
                user!.update(height: heightOption)
                saveUser(user!)
            })
        }
        
        buttons.append(.cancel()) // Додаємо кнопку "Cancel"
        return buttons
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
