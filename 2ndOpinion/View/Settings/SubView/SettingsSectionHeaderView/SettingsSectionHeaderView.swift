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
            .font(.system(size: 16, weight: .medium))
            .lineSpacing(4-6)
            .foregroundColor(Color.black.opacity(0.32))
            .padding(.horizontal, 16)
            .padding(.top, 16)
    }
}
