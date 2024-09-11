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
    
    var user: User?
    
    @StateObject var healthKitManager = HealthKitManager.shared
    @ObservedObject var viewModel = SecondOpinionApp().viewModel
    
    @State private var selectedImage: UIImage?
    @State private var isShowingPhotoPicker = false
    @State private var openLogIn = false
    
    @State private var birthday = Date.now
    @State private var height = ""
    @State private var weight = ""
    @State private var phoneNumber: String = ""
    
    //Hardcoded value as for now to extend it in future
    private let isPremiumUser: Bool = false
    
    var body: some View {
        let user = user ?? User(firstName: "", lastName: "")
        let isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized()
        NavigationStack {
            Form {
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
                        
                        Text("\(user.firstName) \(user.lastName)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        Spacer().frame(height: 8)
                        
                        Text(user.email ?? "")
                            .font(.system(size: 16, weight: .light))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color("grey242"))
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
                    UserDetailRow(label: "Subscription", value: isPremiumUser ? "Premium" : "Free", valueColor: isPremiumUser ? .green : .gray)
                        .onTapGesture {
                            print("Here will be navigation to another screen with subscription")
                        }
                    UserPhoneView()
                }
                
                UserDetailRow(label: "Apple Health", value: isHealthDataAuthorized ? "Connected" : "Not Connected", valueColor: isHealthDataAuthorized ? .green : .red)
                
                Section {
                    DatePicker("Date of birth", selection: $birthday, displayedComponents: .date)
                        .onChange(of: birthday) {
                            user.update(birthday: birthday)
                            saveUser(user)
                        }
                    UserDetailRow(
                        label: "Gender assigned at birth",
                        value: user.gender ?? (isHealthDataAuthorized ? healthKitManager.biologicalSex : ""),
                        actionTitle: "Gender",
                        actionMessage: "Select your gender assigned at birth.",
                        actions: ["Male", "Female", "Prefare not to say"],
                        onValueChanged: { text in
                            user.update(gender: text)
                            saveUser(user)
                        }
                    )
                    Picker("Height", selection: $height) {
                        ForEach(generateHeightOptions(), id: \.self) { height in
                            Text(height).tag(height as String?)
                        }
                    }
                    .onChange(of: height) {
                        user.update(height: height)
                        saveUser(user)
                    }
                    Picker("Weight", selection: $weight) {
                        ForEach(generateWeightOptions(), id: \.self) { weight in
                            Text(weight).tag(weight as String?)
                        }
                    }
                    .onChange(of: weight) {
                        user.update(weight: weight)
                        saveUser(user)
                    }
                    UserDetailRow(
                        label: "Smoking",
                        value: user.smoking ?? "",
                        actionTitle: "Smoking",
                        actionMessage: "Select smoking status",
                        actions: ["Non-smoke", "Smoker", "Former smoker"],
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
                    UserDetailRow(label: "Medical Conditions")
                    UserDetailRow(label: "Medications")
                    UserDetailRow(label: "Allergies")
                } header: {
                    Text("About")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                
                Section {
                    UserDetailRow(label: "Help Center")
                    UserDetailRow(label: "Terms of Service", onRowTap: {
                        guard let url = URL(string: Constants.terms) else { return }
                        UIApplication.shared.open(url)
                    })
                    UserDetailRow(label: "Privacy Policy", onRowTap: {
                        guard let url = URL(string: Constants.privacy) else { return }
                        UIApplication.shared.open(url)
                    })
                } header: {
                    Text("Setting")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                
                UserDetailRow(label: "Log Out", onRowTap: logOut)
            }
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
            }, trailing: Text("Edit"))
        }
        .padding(.top, viewModel.isPlaying ? 29 : 0)
        .fullScreenCover(isPresented: $openLogIn) {
            LoginView()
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
    func UserPhoneView() -> some View {
        HStack {
            Text("Phone Number")
            Spacer()
            TextField("", text: $phoneNumber)
                .multilineTextAlignment(.trailing)
                .keyboardType(.phonePad)
                .foregroundColor(.gray)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button ("Done") {
                            self.hideKeyboard()
                        }
                    }
                }
                .onChange(of: phoneNumber) {
                    if !phoneNumber.isEmpty {
                        phoneNumber = phoneNumber.formatPhoneNumber()
                        user!.update(phone: phoneNumber)
                        saveUser(user!)
                    }
                }
        }
    }
    
    private func generateHeightOptions() -> [String] {
        var heights: [String] = []
        
        for feet in 4...8 {
            for inches in 0...11 {
                heights.append("\(feet)' \(inches)\"")
            }
        }
        
        return heights
    }
    
    private func generateWeightOptions() -> [String] {
        var weights: [String] = []
        
        for weight in stride(from: 40, to: 250, by: 5) {
            weights.append("\(weight) lb")
        }
        
        return weights
    }
    
    private func logOut() {
        let fetchUserDescriptor = FetchDescriptor<User>(sortBy: [SortDescriptor(\User.id)])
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
        await AuthManager().signOut()
        DispatchQueue.main.async {
            openLogIn = true
            print("User has been logged out")
        }
    }
    
    private func saveUser(_ user: User) {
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
    @State var value: String = ""
    var valueColor: Color = .black
    var onRowTap: () -> Void = { }
    
    var actionTitle = ""
    var actionMessage = ""
    var actions: [String] = []
    var onValueChanged: (String) -> Void = { _ in }
    
    @State private var showingActionSheet = false
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.black)
            Spacer()
            Text(value)
                .foregroundColor(valueColor)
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
                    value = text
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
