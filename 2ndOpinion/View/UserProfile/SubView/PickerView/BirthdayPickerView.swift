//
//  BirthdayPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct BirthdayPickerView: View {
    @Binding var birthday: Date?
    @Binding var isPickerVisible: Bool
    var user: UserModelData
    var saveUser: () -> Void
    var healthKitDateOfBirth: Date
    var isHealthDataAuthorized: Bool
    var sixteenYearsAgo: Date
    
    var body: some View {
        UserDetailRowView(
            label: "Date of Birth",
            value: birthday != nil ? birthday!.formatted(date: .long, time: .omitted) :
                (isHealthDataAuthorized ? healthKitDateOfBirth.formatted(date: .long, time: .omitted) : "Not Set"),
            isNavigatable: true,
            onRowTap: {
                isPickerVisible.toggle()
            }
        )
        
        if isPickerVisible {
            VStack {
                Button(action: {
                    if birthday != nil {
                        saveUser()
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
                
                DatePicker("", selection: Binding<Date>(
                    get: { birthday ?? Date() },
                    set: { newValue in
                        birthday = newValue
                    }
                ), in: ...sixteenYearsAgo, displayedComponents: .date)
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .ignoresSafeArea(.keyboard, edges: .bottom)
                    .frame(maxHeight: 450)
                    .background(Color.clear)
                    .labelsHidden()
                    .contentShape(Rectangle())
            }
        }
    }
}
