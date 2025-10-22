//
//  SupportSectionView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 15.10.2024.
//

import SwiftUI

struct SupportSectionView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var websiteViewModel: WebsiteViewModel

    var body: some View {
        Section {
            UserDetailRowView(label: "HelpCenter".localized) {
                open(urlString: Constants.helpCenter)
            }
            UserDetailRowView(label: "TermsOfService".localized) {
                open(urlString: Constants.terms)
            }
            UserDetailRowView(label: "PrivacyPolicy".localized) {
                open(urlString: Constants.privacy)
            }
        } header: {
            HStack {
                Text("SupportAndLegalPolicies".localized)
                    .customFont(style: TypographyStyle.bodyLRegular)
                Spacer()
            }
            .padding(.leading, -16)
        }
    }

    private func open(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        websiteViewModel.openLink(url) 
    }
}
