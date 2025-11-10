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
    let oneHundredTwentyYearsAgo = Calendar.current.date(byAdding: .year, value: -120, to: Date()) ?? Date()
    var user: UserDataModel?
    var healthKitDateOfBirth: Date?
    var isHealthDataAuthorized: Bool
    var isSpecialCase: Bool = false
    var isSpecialCaseAccount: Bool = false
    
    @State private var originalBirthday: String?
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        formatter.locale = Locale.current
        return formatter
    }()
    
    var body: some View {
        UserDetailRowView(
            label: "DateOfBirth".localized,
            value: getDisplayValue(),
            rowBackgroundColor: isSpecialCase ? Color(.grey242) : .white,
            alwaysShowImage: isSpecialCaseAccount,
            isNavigatable: true,
            onRowTap: {
                originalBirthday = birthday
                isPickerVisible.toggle()
            }
        )
        .frame(height: 44)
        .onAppear {
            if isHealthDataAuthorized, let healthKitDate = healthKitDateOfBirth {
                let formattedDate = dateFormatter.string(from: healthKitDate)
                if birthday != formattedDate {
                    birthday = formattedDate
                    saveBirthday()
                }
            }
        }
        
        if isPickerVisible {
            VStack {
                Button(action: {
                    if hasBirthdayChanged() {
                        saveBirthday()
                    }
                    isPickerVisible = false
                }) {
                    Text(hasBirthdayChanged() ? "Done".localized : "Close".localized)
                        .foregroundColor(Color(hex: "#2B99D2"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.grey242))
                        .cornerRadius(14)
                }
                .buttonStyle(.borderless)
                
                DatePicker(
                    "",
                    selection: Binding(
                        get: { determineInitialDate() },
                        set: { newValue in
                            birthday = dateFormatter.string(from: newValue)
                        }
                    ),
                    in: dateRange,
                    displayedComponents: [.date]
                )
                .datePickerStyle(GraphicalDatePickerStyle())
                .background(Color.clear)
                .labelsHidden()
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
    }
    
    private var dateRange: ClosedRange<Date> {
        if isSpecialCase {
            return sixteenYearsAgo...Date()
        } else {
            return oneHundredTwentyYearsAgo...sixteenYearsAgo
        }
    }
    
    private func hasBirthdayChanged() -> Bool {
        return originalBirthday != birthday
    }
    
    private func determineInitialDate() -> Date {
        if isSpecialCase {
            return dateFormatter.date(from: birthday ?? "") ?? sixteenYearsAgo
        }
        
        if let dateString = birthday, let date = dateFormatter.date(from: dateString) {
            return date
        }
        
        if let userBirthday = userViewModel.user?.birthday, let userDate = dateFormatter.date(from: userBirthday) {
            return userDate
        }
        
        if isHealthDataAuthorized, let healthKitDate = healthKitDateOfBirth {
             return healthKitDate
        }
        
        return sixteenYearsAgo
    }
    
    private func saveBirthday() {
        guard let updatedBirthday = birthday, var updatedUser = userViewModel.user else { return }
        updatedUser.birthday = updatedBirthday
        
        Task {
            do {
                await userViewModel.updateUser(user: updatedUser)
                userViewModel.user = updatedUser
            } catch {
                print("Failed to update user: \(error)")
            }
        }
    }
    
    private func getDisplayValue() -> String {
        if let birthday = birthday {
            return birthday
        }
        
        if !isSpecialCase, let userBirthday = userViewModel.user?.birthday {
            return userBirthday
        }
        
        if isHealthDataAuthorized, let healthKitDate = healthKitDateOfBirth {
            DispatchQueue.main.async {
                birthday = dateFormatter.string(from: healthKitDate)
            }
            return dateFormatter.string(from: healthKitDate)
        }
        
        return "PleaseSpecify".localized
    }
}

