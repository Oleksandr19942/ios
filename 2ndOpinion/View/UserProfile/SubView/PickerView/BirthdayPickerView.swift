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
    
    @State private var hasChangedDayMonth = false
    @State private var hasChangedYear = false
    @State private var initialDate: Date? = nil 
    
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
                if isPickerVisible {
                    initialDate = determineInitialDate()
                }
            }
        )
        
        if isPickerVisible {
            VStack {
                DatePicker("", selection: Binding(
                    get: {
                        determineInitialDate()
                    },
                    set: { newValue in
                        let previousDate = initialDate ?? newValue
                        birthday = dateFormatter.string(from: newValue)
                        if !isSpecialCase {
                            saveBirthday()
                        }
                        
                        updateChangedComponents(previousDate: previousDate, newDate: newValue)
                        
                        if hasChangedDayMonth && hasChangedYear {
                            isPickerVisible = false
                            resetChangedFlags()
                        }
                    }
                ),
                in: ...sixteenYearsAgo,
                displayedComponents: [.date]
                )
                .datePickerStyle(GraphicalDatePickerStyle())
                .background(Color.clear)
                .labelsHidden()
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
    }
    
    private func determineInitialDate() -> Date {
        if isSpecialCase {
            return birthday != nil ? dateFormatter.date(from: birthday!) ?? sixteenYearsAgo : sixteenYearsAgo
        }
        if let birthdayString = birthday, let date = dateFormatter.date(from: birthdayString) {
            return date
        }
        if let userBirthday = userViewModel.user?.birthday, let userDate = dateFormatter.date(from: userBirthday) {
            return userDate
        }
        if healthKitDateOfBirth != Date() {
            return healthKitDateOfBirth
        }
        return sixteenYearsAgo
    }

    private func updateChangedComponents(previousDate: Date, newDate: Date) {
        let calendar = Calendar.current

        let prevDayMonth = calendar.dateComponents([.day, .month], from: previousDate)
        let newDayMonth = calendar.dateComponents([.day, .month], from: newDate)
        if prevDayMonth != newDayMonth {
            hasChangedDayMonth = true
        }
        
        let prevYear = calendar.component(.year, from: previousDate)
        let newYear = calendar.component(.year, from: newDate)
        if prevYear != newYear {
            hasChangedYear = true
        }
    }

    private func resetChangedFlags() {
        hasChangedDayMonth = false
        hasChangedYear = false
        initialDate = nil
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

