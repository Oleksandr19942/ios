//
//  ChildProfile.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 02.12.2024.
//

import SwiftUI

struct ChildProfile: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.presentationMode) var presentationMode
    
    @State private var isHealthDataAuthorized = false
    @State private var selectGender = false
    @State private var actions = ["Male", "Female", "Prefer not to say"]
    @State private var showChatScreen = false
    
    @State private var isBirthdayPickerVisible: Bool = false
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var gender: String = ""
    @State private var birthday: String?
    
    var isFormValid: Bool {
        !firstName.isEmpty && !lastName.isEmpty && !gender.isEmpty && birthday != nil
    }
    
    var body: some View {
        VStack {
            HStack {
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .padding(.leading)
                .padding(.top)
                .foregroundColor(Color(hex: "#2B99D2"))
                Spacer()
            }
            
            Image(.childProfile)
                .frame(width: 300, height: 200)
                .padding(.top, 24)
            
            Text(Constants.childAgeLimit)
                .font(.system(size: 16, weight: .regular))
                .lineLimit(3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Form {
                Section {
                    HStack {
                        TextField("Child’s First Name", text: $firstName)
                            .multilineTextAlignment(.leading)
                    }
                    HStack {
                        TextField("Child’s Last Name", text: $lastName)
                            .multilineTextAlignment(.leading)
                    }
                    VStack {
                        BirthdayPickerView(
                            birthday: $birthday,
                            isPickerVisible: $isBirthdayPickerVisible,
                            healthKitDateOfBirth: healthKitManager.dateOfBirth,
                            isHealthDataAuthorized: isHealthDataAuthorized,
                            isSpecialCase: true
                        )
                    }
                    HStack {
                        Text("Gender")
                        Spacer()
                        Text(gender.isEmpty ? "" : gender)
                            .foregroundColor(.gray)
                    }
                    .contentShape(Rectangle())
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
                }
                .listRowBackground(Color("grey224"))
            }
            .background(Color.clear)
            .scrollContentBackground(.hidden)
            
            Button(action: {
                Task {
                    let newAccount = User(
                        firstName: firstName,
                        lastName: lastName,
                        gender: gender,
                        birthday: birthday
                    )
                    let isSuccess = await userViewModel.addAssociatedAccount(account: newAccount)
                    if isSuccess, let createdUserID = userViewModel.activeAccount?.id {
                           if chatViewModel.chat == nil {
                               await chatViewModel.createChat(for: createdUserID)
                           }
                           
                           await MainActor.run {
                               showChatScreen = true
                           }
                       }
                }
            }) {
                Text("Continue")
                    .fontWeight(.semibold)
                    .frame(height: 48)
                    .frame(maxWidth: .infinity)
                    .background(isFormValid ? Color(.blue43) : Color(.gray))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 26)
            }
            .disabled(!isFormValid)
            .fullScreenCover(isPresented: $showChatScreen) {
                ChatView()
            }
        }
    }
    
    private func actionSheetButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = actions.map { text in
                .default(Text(text), action: {
                    gender = text
                })
        }
        buttons.append(.cancel())
        return buttons
    }
}

