//
//  ProfileChildRow.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.10.2025.
//

import SwiftUI

struct ProfileChildRow: View {
    let title: String
    let text: String
    var placeholder: String = "Not set".localized
    var showDivider: Bool = true

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .customFont(style: .bodyLRegular)
                Spacer()
                
                Text(text.isEmpty ? placeholder : text)
                    .customFont(style: .bodyLRegular)
                    .foregroundColor(text.isEmpty ? .gray : Color.black.opacity(0.56))
                    .multilineTextAlignment(.trailing)

                if text.isEmpty {
                    Image(.arrowRightGray)
                        .padding(.leading, 4)
                }
            }
            .frame(height: 44)
            .padding(.horizontal, 16)

            if showDivider {
               UniversalDivider()  
            }
        }
        .background(Color.white)
    }
}
