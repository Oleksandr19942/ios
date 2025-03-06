//
//  UserDetailSectionView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 15.10.2024.
//

import SwiftUI


struct UserDetailSectionView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    var isPremiumUser: Bool
    @Binding var phoneNumber: String
    var user: UserDataModel

    var body: some View {
        Section {
//            UserDetailRowView(
//                label: "Subscription",
//                value: isPremiumUser ? "Premium" : "Free Plan",
//                valueColor: isPremiumUser ? .green : .gray
//            )
            
            HStack {
                Text("Phone Number")
                Spacer()
                KeyboardToolbarTextField(text: $phoneNumber, placeholder: "XXX-XXX-XXXX", textColor: .gray)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 120)
                    .onChange(of: phoneNumber) { newValue in
                        let formattedPhoneNumber = newValue.formatPhoneNumber()
                        phoneNumber = formattedPhoneNumber
                    }
            }
        }
        .onChange(of: phoneNumber) { newPhoneNumber in
            Task {
                if newPhoneNumber.isCompletePhoneNumber() {
                    await updatePhoneNumber(newPhoneNumber)
                }
            }
        }
    }

    private func updatePhoneNumber(_ newPhoneNumber: String) async {
        guard var user = userViewModel.user else { return }
        user.phone = newPhoneNumber
        await userViewModel.updateUser(user: user)
    }
}
