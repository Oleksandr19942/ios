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
    var showText: Bool = true

    var body: some View {
        Button(action: {
            dismiss()
            openSideBar?()
        }) {
            HStack(spacing: 4) {
                Image(.arrowLeft)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                if showText {
                    Text("Back".localized)
                        .foregroundColor(Color(hex: "#2B99D2"))
                }
            }
        }
        .padding(.leading)
    }
}
