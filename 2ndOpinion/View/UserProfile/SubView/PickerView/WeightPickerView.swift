//
//  WeightPickerView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct WeightPickerView: View {
    @Binding var weight: String
    @Binding var isPickerVisible: Bool
    var user: UserModelData
    var saveUser: () -> Void
    var healthKitWeight: Double
    
    var body: some View {
        UserDetailRowView(
            label: "Weight",
            value: user.weight ?? String(healthKitWeight),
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
                
                Picker("Select weight", selection: $weight) {
                    ForEach(UnitConverter().generateWeightOptions(), id: \.self) { weightOption in
                        Text(weightOption).tag(weightOption) 
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .frame(height: 130)
            }
        }
    }
}
