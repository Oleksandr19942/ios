//
//  SettingsSectionHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct SettingsSectionHeaderView: View {
    let title: String
    
    var body: some View {
        Text(title.localized)
            .customFont(style: .bodyMMedium)
            .foregroundColor(Color.black.opacity(0.56))
            .padding(.horizontal, 16)
            .padding(.top, 16)
    }
}
