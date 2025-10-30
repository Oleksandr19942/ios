//
//  ProfileChildRow.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.10.2025.
//

import SwiftUI

struct ProfileChildRow: View {
    let title: String
    @Binding var text: String
    var placeholder: String = "Not set".localized
    var showDivider: Bool = true

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .customFont(style: .bodyLRegular)
                Spacer()
                TextField("", text: $text, prompt: Text(placeholder).foregroundColor(.gray))
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(.gray)
                
                if text.isEmpty {
                     Image(.arrowRightGray)
                         .padding(.leading, 4)
                 }
            }
            .frame(height: 44)
            .padding(.horizontal, 16)

            if showDivider {
                Divider()
                    .background(Color(.grey242))
            }
        }
        .background(Color.white)
    }
}
