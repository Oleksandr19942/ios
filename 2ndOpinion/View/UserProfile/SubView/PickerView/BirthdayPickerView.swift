//
//  BirthdayPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct BirthdayPickerView: View {
    @Binding var birthday: Date
    @Binding var isPickerVisible: Bool
    var user: UserModelData
    var saveUser: () -> Void
    var healthKitDateOfBirth: Date
    var isHealthDataAuthorized: Bool
    var sixteenYearsAgo: Date
    
    var body: some View {
        UserDetailRowView(
            label: "Date of Birth",
            value: user.birthday?.formatted(date: .long, time: .omitted) ?? (isHealthDataAuthorized ? healthKitDateOfBirth.formatted(date: .long, time: .omitted) : "Not Set"),
            isNavigatable: true,
            onRowTap: {
                isPickerVisible.toggle()
            }
        )
        
        if isPickerVisible {
            VStack {
                Button(action: {
                    saveUser()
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
                
                DatePicker("Select Date", selection: $birthday, in: ...sixteenYearsAgo, displayedComponents: .date)
                    .datePickerStyle(WheelDatePickerStyle())
                    .frame(height: 170)
                    .padding(.top)
            }
        }
    }
}
