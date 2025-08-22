//
//  SubscriptionLinksView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.08.2025.
//

import SwiftUI

struct SubscriptionLinksView: View {
    @EnvironmentObject var websiteViewModel: WebsiteViewModel
    
    var body: some View {
        Text(attributedString)
            .customFont(style: TypographyStyle.bodyMRegular)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .onOpenURL { url in
                websiteViewModel.selectedURL = url
                websiteViewModel.isShowingSheet = true
            }
    }
    
    private var attributedString: AttributedString {
        var string = AttributedString("\("BySubscribing".localized) ")
        var terms = AttributedString("TermsOfService".localized)
        var andText = AttributedString(" and ")
        var privacy = AttributedString("PrivacyPolicy".localized)
        
        terms.link = URL(string: Constants.terms)
        privacy.link = URL(string: Constants.privacy)
        
        string.foregroundColor = .gray
        terms.foregroundColor = .blue43
        andText.foregroundColor = .gray
        privacy.foregroundColor = .blue43
        
        string.append(terms)
        string.append(andText)
        string.append(privacy)
        
        return string
    }
}
