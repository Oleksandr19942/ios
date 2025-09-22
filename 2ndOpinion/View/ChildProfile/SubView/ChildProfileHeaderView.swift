//
//  ChildProfileHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.09.2025.
//

import SwiftUI

struct ChildProfileHeaderView: View {
    var body: some View {
        VStack(spacing: 2) {
            Image(.childProfile)
                .resizable()
                .frame(width: 64, height: 64)
            
            Text("create".localized)
                .customFont(style: .h1Bold)
            
            Text("child_account".localized)
                .customFont(style: .h1Bold)
            
            Text("child_age_limit_description".localized)
                .customFont(style: .bodyMRegular)
                .foregroundColor(Color.black.opacity(0.56))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .padding(.top, 4)
        }
        .padding(.top)
    }
}
