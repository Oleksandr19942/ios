//
//  AccountHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.11.2025.
//

import SwiftUI

struct AccountHeaderView: View {
    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 52)
            
            Text("account_information".localized)
                .customFont(style: .h2Bold)
                .multilineTextAlignment(.center)
            
            Spacer().frame(height: 3)
            
            Text("verify_information".localized)
                .foregroundColor(Color.black.opacity(0.56))
                .customFont(style: .bodyLRegular)
                .multilineTextAlignment(.center)
        }
    }
}
