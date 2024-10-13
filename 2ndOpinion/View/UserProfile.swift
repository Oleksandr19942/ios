//
//  UserProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import Foundation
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
    @State private var height = ""
    @State private var weight = ""
    @State private var phoneNumber: String = ""
    
    @State private var typeToEdit = AppleHealthType.conditions
    @State private var navigateToAppleHealthTypePage = false
    @State private var navigateToEditName = false
    
    //Hardcoded value as for now to extend it in future
    private let isPremiumUser: Bool = false
    private let converter = UnitConverter()
    
    var body: some View {
        let user = user ?? UserModelData(firstName: "", lastName: "")
        let isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized()
        NavigationStack {
            List {
                Section { } header: {
                    VStack {
                        VStack {
                            Image(uiImage: user.avatar?.toImage() ?? .avatarNotSet)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipShape(Circle())
                            
                            Text("Edit")
                                .font(.system(size: 16, weight: .light))
                                .foregroundColor(.blue)
                        }
                        .onTapGesture {
                            isShowingPhotoPicker = true
                        }
                        
                        Spacer().frame(height: 8)
                        
                        Text(user.getFullName())
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        Spacer().frame(height: 8)
                        
                        Text(user.email ?? "")
                            .font(.system(size: 16, weight: .light))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .background(.grey242)
                    .sheet(isPresented: $isShowingPhotoPicker) {
                        PhotoPicker(selectedImage: $selectedImage)
                    }
                    .onChange(of: selectedImage) {
                        let avatar = selectedImage?.toPngString()
                        user.update(avatar: avatar)
                        saveUser(user)
                    }
                }
                .textCase(nil)
                
                Section {
                    UserDetailRow(
                        label: "Subscription",
                        value: isPremiumUser ? "Premium" : "Free",
                        valueColor: isPremiumUser ? .green : .gray
                    )
                    .onTapGesture {
                        print("Here will be navigation to another screen with subscription")
                    }
                    HStack {
                        Text("Phone Number")
                        Spacer()
                        TextField("XXX-XXX-XXXX", text: $phoneNumber)
                            .keyboardType(.phonePad)
                            .multilineTextAlignment(.trailing)
                            .onChange(of: phoneNumber) {
                                user.update(phone: phoneNumber.formatPhoneNumber())
                                saveUser(user)
                            }
                    }
                }
                .listSectionSpacing(16)
                
                UserDetailRow(
                    label: "Apple Health",
                    value: isHealthDataAuthorized ? "Connected" : "Not Connected",
                    valueColor: isHealthDataAuthorized ? .green : .red
                )
                
                Section {
                    UserDetailRow(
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
                    UserDetailRow(
                        label: "Gender",
                        value: user.gender ?? (isHealthDataAuthorized ? healthKitManager.biologicalSex : ""),
                        actionTitle: "Gender",
                        actionMessage: "Select your gender assigned at birth.",
                        actions: ["Male", "Female", "Prefer not to say"],
                        onValueChanged: { text in
                            user.update(gender: text)
                            saveUser(user)
                        }
                    )
                    // Fixed Height Picker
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
                    UserDetailRow(
                        label: "Smoking",
                        value: user.smoking ?? "",
                        actionTitle: "Smoking",
                        actionMessage: "Select smoking status",
                        actions: ["Non-smoker", "Smoker", "Former smoker"],
                        onValueChanged: { text in
                            user.update(smoking: text)
                            saveUser(user)
                        }
                    )
                    UserDetailRow(
                        label: "Alcohol Consumption",
                        value: user.alcohol ?? "",
                        actionTitle: "Alcohol Consumption",
                        actionMessage: "Select alcohol consumption frequency",
                        actions: ["Never", "Occasionally", "Socially", "Regularly", "Heavy"],
                        onValueChanged: { text in
                            user.update(alcohol: text)
                            saveUser(user)
                        }
                    )
                    UserDetailRow(
                        label: "Activity Level",
                        value: user.activity ?? "",
                        actionTitle: "Activity Level",
                        actionMessage: "Select activity level",
                        actions: ["Sedentary", "Active", "Very active"],
                        onValueChanged: { text in
                            user.update(activity: text)
                            saveUser(user)
                        }
                    )
                    .buttonStyle(BorderlessButtonStyle())
                    UserDetailRow(
                        label: "Conditions",
                        value: user.medicalConditions ?? "",
                        isNavigatable: true,
                        onRowTap: {
                        typeToEdit = .conditions
                        navigateToAppleHealthTypePage = true
                    })
                    UserDetailRow(
                        label: "Medications",
                        value: user.medications ?? "",
                        isNavigatable: true,
                        onRowTap: {
                        typeToEdit = .medications
                        navigateToAppleHealthTypePage = true
                    })
                    UserDetailRow(
                        label: "Allergies",
                        value: user.allergies ?? "",
                        isNavigatable: true,
                        onRowTap: {
                        typeToEdit = .allergies
                        navigateToAppleHealthTypePage = true
                    })
                } header: {
                    Text("About")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                }
                .listSectionSpacing(16)
                
                Section {
                    UserDetailRow(label: "Help Center")
                    UserDetailRow(label: "Terms of Service", onRowTap: {
                        guard let url = URL(string: Constants.terms) else { return }
                        UIApplication.shared.open(url)
                    })
                    .buttonStyle(BorderlessButtonStyle())
                    UserDetailRow(label: "Privacy Policy", onRowTap: {
                        guard let url = URL(string: Constants.privacy) else { return }
                        UIApplication.shared.open(url)
                    })
                    .buttonStyle(BorderlessButtonStyle())
                } header: {
                    Text("Setting")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                }
                .listSectionSpacing(16)
                
                UserDetailRow(label: "Log Out", onRowTap: logOut)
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

struct UserDetailRow: View {
    var label: String
    var value: String = ""
    var valueColor: Color = .gray
    var isNavigatable = false
    var onRowTap: () -> Void = { }
    
    var actionTitle = ""
    var actionMessage = ""
    var actions: [String] = []
    var onValueChanged: (String) -> Void = { _ in }
    
    @State private var showingActionSheet = false
    
    var body: some View {
        HStack(spacing: 0) {
            Text(label)
                .foregroundColor(.black)
            Spacer()
            Text(value)
                .foregroundColor(valueColor)
            if isNavigatable {
                Image("arrow_right_gray")
            }
        }
        .background(Color.white)
        .onTapGesture {
            showingActionSheet = !actions.isEmpty
            onRowTap()
        }
        .actionSheet(isPresented: $showingActionSheet) {
            ActionSheet(
                title: Text(label),
                message: Text(actionMessage),
                buttons: actionSheetButtons()
            )
        }
    }
    
    func actionSheetButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = actions.map { text in
                .default(Text(text), action: {
                    onValueChanged(text)
                })
        }
        buttons.append(.cancel())
        return buttons
    }
}

#Preview {
    UserProfile()
}
