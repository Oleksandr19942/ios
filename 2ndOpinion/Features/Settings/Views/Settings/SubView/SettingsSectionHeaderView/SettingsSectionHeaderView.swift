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
            .foregroundColor(Constants.ForegroundForegroundTertiary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 16)
    }
}

struct SettingsSectionGroup<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 4) {
            SettingsSectionHeaderView(title: title)
            UniversalSectionView(topPadding: 0) {
                content
            }
        }
    }
}
