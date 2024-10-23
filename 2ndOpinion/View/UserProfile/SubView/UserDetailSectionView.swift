//
//  UserDetailSectionView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 15.10.2024.
//

import SwiftUI

struct UserDetailSectionView: View {
    var isPremiumUser: Bool
    @Binding var phoneNumber: String
    var user: UserModelData
    var saveUser: (UserModelData) -> Void

    var body: some View {
        Section {
            UserDetailRowView(
                label: "Subscription",
                value: isPremiumUser ? "Premium" : "Free Plan",
                valueColor: isPremiumUser ? .green : .gray
            )
            .onTapGesture {
 
            }
            HStack {
                Text("Phone Number")
                Spacer()
                TextField("XXX-XXX-XXXX", text: $phoneNumber)
                    .keyboardType(.phonePad)
                    .multilineTextAlignment(.trailing)
                    .onChange(of: phoneNumber) { newValue in
                        let formattedPhoneNumber = newValue.formatPhoneNumber()
                        phoneNumber = formattedPhoneNumber
                        // Оновлюємо телефон у користувача
                                             user.phone = formattedPhoneNumber

                                             // Викликаємо метод збереження
                                             saveUser(user)
                    }
            }
        }
    }
}

