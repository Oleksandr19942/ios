//
//  LoginConsentView.swift
//  2ndOpinion
//
//  Created by Cursor on 06.05.2026.
//

import SwiftUI

struct LoginConsentView: View {
    let onLinkTap: (URL) -> Void
    
    var body: some View {
        Text(consentText)
            .font(.system(size: 12, weight: .regular, design: .default))
            .multilineTextAlignment(.center)
            .foregroundColor(Constants.ForegroundForegroundSecondary)
            .frame(maxWidth: .infinity, alignment: .top)
            .environment(\.openURL, OpenURLAction { url in
                onLinkTap(url)
                return .handled
            })
    }
    
    private var consentText: AttributedString {
        let termsText = String(localized: "TermsOfService")
        let privacyText = String(localized: "PrivacyPolicy")
        var text = AttributedString(
            String(localized: "login_consent_text")
        )
        
        if let termsRange = text.range(of: termsText),
           let termsURL = URL(string: Constants.terms) {
            text[termsRange].link = termsURL
            text[termsRange].font = .system(size: 12, weight: .medium, design: .default)
            text[termsRange].foregroundColor = .black
        }
        
        if let privacyRange = text.range(of: privacyText),
           let privacyURL = URL(string: Constants.privacy) {
            text[privacyRange].link = privacyURL
            text[privacyRange].font = .system(size: 12, weight: .medium, design: .default)
            text[privacyRange].foregroundColor = .black
        }
        
        return text
    }
}
