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
    var user: User
    var healthKitDateOfBirth: Date
    var isHealthDataAuthorized: Bool

    var body: some View {
        UserDetailRowView(
            label: "Date of Birth",
            value: userViewModel.user?.birthday ?? healthKitDateOfBirth.formatted(date: .long, time: .omitted),
            isNavigatable: true,
            onRowTap: {
                isPickerVisible.toggle()
            }
        )
        
        if isPickerVisible {
            VStack {
                Button(action: {
                    if let updatedBirthday = birthday, var updatedUser = userViewModel.user {
                        updatedUser.birthday = updatedBirthday
                        Task {
                            await userViewModel.updateUser(user: updatedUser)
                        }
                    }
                    isPickerVisible.toggle()
                }) {
                    Text("Done")
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.grey242))
                        .cornerRadius(14)
                }
                .contentShape(Rectangle())
                .buttonStyle(PlainButtonStyle())

                DatePicker("", selection: Binding(
                    get: {
                        if let birthdayString = birthday, let date = DateFormatter().date(from: birthdayString) {
                            return date
                        }
                        return Date()
                    },
                    set: { newValue in
                        let dateFormatter = DateFormatter()
                        dateFormatter.dateFormat = "yyyy-MM-dd"
                        birthday = dateFormatter.string(from: newValue)
                    }
                ), in: ...sixteenYearsAgo, displayedComponents: .date)
                .datePickerStyle(GraphicalDatePickerStyle())
                .frame(maxHeight: 450)
                .background(Color.clear)
                .labelsHidden()
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
    }
}
