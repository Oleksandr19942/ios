//
//  HeightPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct HeightPickerView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Binding var height: String
    @Binding var isPickerVisible: Bool
    var user: UserDataModel
    var healthKitHeight: Double
    var isHealthDataAuthorized: Bool
    
    @State private var initialHeight: String = ""
    
    var body: some View {
        UserDetailRowView(
            label: "Height".localized,
            value: userViewModel.user?.height ?? "\(Int(healthKitHeight)) \("cm".localized)",
            isNavigatable: true,
            onRowTap: {
                if height.isEmpty {
                    height = userViewModel.user?.height ?? "\(Int(healthKitHeight)) \("cm".localized)"
                }
                initialHeight = height
                isPickerVisible.toggle()
            }
        )
        
        if isPickerVisible {
            VStack {
                Button(action: {
                    if var updatedUser = userViewModel.user {
                        if height != initialHeight {
                            updatedUser.height = height
                            Task {
                                await userViewModel.updateUser(user: updatedUser)
                            }
                        }
                    }
                    isPickerVisible.toggle()
                }) {
                    Text(height != initialHeight ? "Done".localized : "Close".localized)
                        .foregroundColor(Color(hex: "#2B99D2"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.grey242))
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
                .onAppear {
                    if height.isEmpty {
                        height = userViewModel.user?.height ?? "\(Int(healthKitHeight)) \("cm".localized)"
                    }
                }
            }
        }
    }
}
