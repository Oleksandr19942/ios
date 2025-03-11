//
//  MedicalRecordsHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.02.2025.
//

import SwiftUI

struct MedicalRecordsHeaderView: View {
    @Binding var openMedecalRecordsView: Bool
    var action: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            BackButtonView(dismiss: { openMedecalRecordsView = false })
            Spacer()
            Button(action: {
                action?()
            }) {
                Text("Add")
                    .foregroundColor(Color(hex: "#2B99D2"))
                    .padding(.trailing)
            }
        }
        .overlay(
            Text("Medical Records")
                .font(.headline)
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .center)
        )
        .padding(.top, 8)
    }
}

#Preview {
    MedicalRecordsHeaderView( openMedecalRecordsView: .constant(true), action: { })
}
