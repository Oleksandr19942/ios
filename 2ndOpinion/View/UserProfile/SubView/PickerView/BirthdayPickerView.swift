//
//  BirthdayPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct BirthdayPickerView: View {
    @Binding var birthday: String? 
    @Binding var isPickerVisible: Bool
    var user: User
    var saveUser: () -> Void
    var healthKitDateOfBirth: Date
    var isHealthDataAuthorized: Bool
    var sixteenYearsAgo: Date

    var body: some View {
        UserDetailRowView(
            label: "Date of Birth",
            value: birthday != nil ? birthday! :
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

                // Використовуємо DatePicker з конвертацією
                DatePicker("", selection: Binding<Date>(
                    get: {
                        if let birthdayString = birthday {
                            // Спробуйте перетворити рядок у дату
                            let dateFormatter = DateFormatter()
                            dateFormatter.dateFormat = "yyyy-MM-dd" // Формат дати
                            return dateFormatter.date(from: birthdayString) ?? Date() // Повертаємо поточну дату, якщо конвертація не вдається
                        }
                        return Date() // Якщо день народження не встановлено, повертаємо поточну дату
                    },
                    set: { newValue in
                        // Конвертуємо дату назад у рядок
                        let dateFormatter = DateFormatter()
                        dateFormatter.dateFormat = "yyyy-MM-dd" // Формат дати
                        birthday = dateFormatter.string(from: newValue)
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
