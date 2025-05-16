//
//  BackButtonView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 12.01.2025.
//

import SwiftUI

struct BackButtonView: View {
    var dismiss: () -> Void
    var openSideBar: (() -> Void)?
    
    var body: some View {
        Button(action: {
            dismiss()
            openSideBar?()
        }) {
            HStack {
                Image(systemName: "chevron.left")
                    .foregroundColor(Color(hex: "#2B99D2"))
                Text("Back")
                    .foregroundColor(Color(hex: "#2B99D2"))
            }
        }
        .padding(.leading)
    }
}
