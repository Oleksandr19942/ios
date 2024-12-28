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
    var isSpecialCaseAccount: Bool = false
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    var body: some View {
        UserDetailRowView(
            label: "Date of Birth",
            value: getDisplayValue(),
            rowBackgroundColor: isSpecialCase ? Color("grey242") : .white,
            alwaysShowImage: isSpecialCaseAccount,
            isNavigatable: true,
            onRowTap: {
                isPickerVisible.toggle()
            }
        )
        
        if isPickerVisible {
            VStack {
                DatePicker("", selection: Binding(
                    get: {
                        if isSpecialCase {
                            //                            return birthday != nil ? dateFormatter.date(from: birthday!) ?? Date() : Date()
                            return birthday != nil ? dateFormatter.date(from: birthday!) ?? sixteenYearsAgo : sixteenYearsAgo
                        }
                        if let birthdayString = birthday, let date = dateFormatter.date(from: birthdayString) {
                            return date
                        } else if let userBirthday = userViewModel.user?.birthday, let userDate = dateFormatter.date(from: userBirthday) {
                            return userDate
                        } else if healthKitDateOfBirth != Date() {
                            return healthKitDateOfBirth
                        }
                        return sixteenYearsAgo
                    },
                    set: { newValue in
                        let previousDate = birthday != nil ? dateFormatter.date(from: birthday!) : nil
                        birthday = dateFormatter.string(from: newValue)
                        if !isSpecialCase {
                            saveBirthday()
                        }
                        
                        if shouldClosePicker(previousDate: previousDate, newDate: newValue) {
                            isPickerVisible = false
                        }
                    }
                ),
                           in: ...sixteenYearsAgo,
                           displayedComponents: .date
                )
                .datePickerStyle(GraphicalDatePickerStyle())
                .background(Color.clear)
                .labelsHidden()
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
    }

    private func shouldClosePicker(previousDate: Date?, newDate: Date) -> Bool {
        guard let previousDate = previousDate else { return true }
        let calendar = Calendar.current
        
        let prevDay = calendar.component(.day, from: previousDate)
        let newDay = calendar.component(.day, from: newDate)
        let prevMonth = calendar.component(.month, from: previousDate)
        let newMonth = calendar.component(.month, from: newDate)
        
        return prevDay != newDay || prevMonth != newMonth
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
        if !isSpecialCase, let userBirthday = userViewModel.user?.birthday {
            return userBirthday
        }
        if isHealthDataAuthorized {
            return healthKitDateOfBirth.formatted(date: .long, time: .omitted)
        }
        return "Please specify"
    }
}

