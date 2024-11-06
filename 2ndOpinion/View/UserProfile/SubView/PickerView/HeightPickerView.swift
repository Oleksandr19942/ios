//
//  HeightPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct HeightPickerView: View {
    @Binding var height: String
    @Binding var isPickerVisible: Bool
    var user: User
    var saveUser: (User) -> Void // Pass updated user to the saveUser closure
    var healthKitHeight: Double
    
    var body: some View {
        UserDetailRowView(
            label: "Height",
            value: user.height ?? String(healthKitHeight),
            isNavigatable: true,
            onRowTap: {
                isPickerVisible.toggle()
            }
        )
        
        if isPickerVisible {
            VStack {
                Button(action: {
                    var updatedUser = user
                      updatedUser.height = height // height повинен бути рядком
                      saveUser(updatedUser)
                      isPickerVisible.toggle()
                }) {
                    Text("Done")
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.systemGray5))
                        .cornerRadius(14)
                }
                .contentShape(Rectangle())
                .buttonStyle(PlainButtonStyle())
                
                Picker("", selection: $height) {
                    ForEach(UnitConverter().generateHeightOptions(), id: \.self) { heightOption in
                        Text(heightOption).tag(heightOption)
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .frame(height: 130)
            }
        }
    }
}


