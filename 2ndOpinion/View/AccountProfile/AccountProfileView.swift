//
//  AccountInformation.swift
//  2ndOpinion
//
//  Created by Nikandr on 18.09.2024.
//

import SwiftUI

struct AccountProfileView: View {
    
    @Environment(\.modelContext) private var viewContext
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var userViewModel: UserViewModel
    
    @State private var navigateToEditName = false
    @State private var navigateToSyncAppleHealth = false
    @State private var navigateToChat = false
    @State private var isHealthDataAuthorized = false
    @State private var selectGender = false
    @State private var actions = ["Male", "Female", "Prefer not to say"]
    
    @State private var name = ""
    @State private var birthday: String?
    @State private var gender = ""
    @State private var isBirthdayPickerVisible: Bool = false
    @State private var showAlert = true
    var user: User
    
    var body: some View {
        
        VStack {
            Spacer().frame(height: 52)
            
            Text("Account\n Information")
                .font(.system(size: 34, weight: .bold))
                .multilineTextAlignment(.center)
            
            Spacer().frame(height: 16)
            
            Text("Please verify that your personal\n information is accurate")
                .font(.system(size: 18, weight: .regular))
                .multilineTextAlignment(.center)
            
            Form {
                Section {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(userViewModel.user?.displayName ?? "")
                            .foregroundColor(.gray)
                        Image(.arrowRightGray)
                    }
                    .onTapGesture {
                        navigateToEditName = true
                    }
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
                    HStack {
                        Text("Gender")
                        Spacer()
                        Text(gender == "" ? "Prefer not to say" : gender)
                            .foregroundColor(.gray)
                    }
                    .onTapGesture {
                        selectGender = true
                    }
                    .actionSheet(isPresented: $selectGender) {
                        ActionSheet(
                            title: Text("Gender"),
                            message: Text("Select your gender assigned at birth."),
                            buttons: actionSheetButtons()
                        )
                    }
                } header: {
                    
                }
            }
            .onAppear {
                isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized()
//                name = userViewModel.getFullName()
//                birthday = userViewModel.user?.birthday
//                gender = userViewModel.user.gender ?? ""
//                showAlert = true
                print("User name: \(userViewModel.user?.displayName ?? "No user")")
            }
            
            Button(action: {
                Task {
//                    await userViewModel.updateUser(userData: user)
                    if isHealthDataAuthorized {
                        navigateToChat = true
                    } else {
                        navigateToSyncAppleHealth = true
                    }
                }
            }) {
                Text("Continue")
                    .fontWeight(.semibold)
                    .frame(height: 48)
                    .frame(maxWidth: .infinity)
                    .background(Color(.blue43))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 26)
            }
        }
        .background(Color(.grey242))
        .fullScreenCover(isPresented: $navigateToChat) {
            ChatView()
        }
        .fullScreenCover(isPresented: $navigateToSyncAppleHealth) {
            SyncAppleHealthView()
        }
        .fullScreenCover(isPresented: $navigateToEditName) {
            EditNameView(user: user)
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("IMPORTANT"),
                message: Text("A minimum allowed age is 16."),
                dismissButton: .default(Text("OK"))
            )
        }

    }
    
    private func actionSheetButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = actions.map { text in
                .default(Text(text), action: {
                    gender = text
//                    user.update(gender: text)
//                    saveUser(user)
                })
        }
        buttons.append(.cancel())
        return buttons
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
