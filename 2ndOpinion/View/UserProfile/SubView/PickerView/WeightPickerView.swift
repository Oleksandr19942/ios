//
//  WeightPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct WeightPickerView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Binding var weight: String
    @Binding var isPickerVisible: Bool
    var user: UserDataModel
    var healthKitWeight: Double
    var isHealthDataAuthorized: Bool
    
    @State private var initialWeight: String = ""
    
    var body: some View {
        UserDetailRowView(
            label: "Weight",
            value: userViewModel.user?.weight ?? "\(Int(healthKitWeight)) kg",
            isNavigatable: true,
            onRowTap: {
                if weight.isEmpty {
                    weight = userViewModel.user?.weight ?? "\(Int(healthKitWeight)) kg"
                }
                initialWeight = weight
                isPickerVisible.toggle()
            }
        )

        if isPickerVisible {
            VStack {
                Button(action: {
                    if var updatedUser = userViewModel.user {
                        if weight != initialWeight {
                            updatedUser.weight = weight
                            Task {
                                await userViewModel.updateUser(user: updatedUser)
                            }
                        }
                    }
                    isPickerVisible.toggle()
                }) {
                    Text(weight != initialWeight ? "Done" : "Close")
                        .foregroundColor(Color(hex: "#2B99D2"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.grey242))
                        .cornerRadius(14)
                }
                .contentShape(Rectangle())
                .buttonStyle(PlainButtonStyle())
                
                Picker("", selection: $weight) {
                    ForEach(UnitConverter().generateWeightOptions(), id: \.self) { weightOption in
                        Text(weightOption).tag(weightOption)
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .frame(height: 130)
                .onAppear {
                    if weight.isEmpty {
                        weight = userViewModel.user?.weight ?? "\(Int(healthKitWeight)) kg"
                    }
                }
            }
        }
    }
}
