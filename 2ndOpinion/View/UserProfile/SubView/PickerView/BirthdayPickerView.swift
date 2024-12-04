//
//  BirthdayPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct BirthdayPickerView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Binding var birthday: String?
    @Binding var isPickerVisible: Bool
    let sixteenYearsAgo = Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date()
    var user: User?
    var healthKitDateOfBirth: Date
    var isHealthDataAuthorized: Bool
    var isSpecialCase: Bool = false

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    var body: some View {
        UserDetailRowView(
            label: "Date of Birth",
            value: getDisplayValue(),
            rowBackgroundColor: isSpecialCase ? Color("grey224") : .white,
            isNavigatable: true,
            onRowTap: {
                isPickerVisible.toggle()
            }
        )
        
        if isPickerVisible {
            VStack {
//                Button(action: {
//                    saveBirthday()
//                    isPickerVisible.toggle()
//                }) {
//                    Text("Done")
//                        .foregroundColor(.blue)
//                        .frame(maxWidth: .infinity)
//                        .frame(height: 50)
//                        .background(Color(.grey242))
//                        .cornerRadius(14)
//                }
//                .contentShape(Rectangle())
//                .buttonStyle(PlainButtonStyle())

                DatePicker("", selection: Binding(
                    get: {
                        if let birthdayString = birthday, let date = dateFormatter.date(from: birthdayString) {
                            return date
                        } else if let userBirthday = userViewModel.user?.birthday, let userDate = dateFormatter.date(from: userBirthday) {
                            return userDate 
                        }
                        return sixteenYearsAgo
                    },
                    set: { newValue in
                        birthday = dateFormatter.string(from: newValue)
                        saveBirthday()
                    }
                ), in: ...sixteenYearsAgo, displayedComponents: .date)
                .datePickerStyle(GraphicalDatePickerStyle())
                .background(Color.clear)
                .labelsHidden()
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
    }
    
    private func saveBirthday() {
        guard let updatedBirthday = birthday else { return }
        guard var updatedUser = userViewModel.user else { return }
        updatedUser.birthday = updatedBirthday
        
        Task {
            await userViewModel.updateUser(user: updatedUser)
            userViewModel.user = updatedUser
        }
    }
    
    private func getDisplayValue() -> String {
        if let birthday = birthday {
            return birthday
        }
        if let userBirthday = userViewModel.user?.birthday {
            return userBirthday
        }
        if isHealthDataAuthorized {
            return healthKitDateOfBirth.formatted(date: .long, time: .omitted)
        }
        return ""
    }
}

