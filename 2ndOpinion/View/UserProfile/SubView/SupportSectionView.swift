//
//  SupportSectionView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 15.10.2024.
//

import SwiftUI

struct SupportSectionView: View {
    var body: some View {
        Section {
            UserDetailRowView(label: "HelpCenter".localized, onRowTap: {
                guard let url = URL(string: Constants.helpCenter) else { return }
                UIApplication.shared.open(url)
            })
            UserDetailRowView(label: "TermsOfService".localized, onRowTap: {
                guard let url = URL(string: Constants.terms) else { return }
                UIApplication.shared.open(url)
            })
            UserDetailRowView(label: "PrivacyPolicy".localized, onRowTap: {
                guard let url = URL(string: Constants.privacy) else { return }
                UIApplication.shared.open(url)
            })
        } header: {
            HStack {
                Text("SupportAndLegalPolicies".localized)
                    .customFont(style: TypographyStyle.bodyLRegular)
                Spacer()
            }
            .padding(.leading, -20)
        }
        .listSectionSpacing(16)
    }
}
