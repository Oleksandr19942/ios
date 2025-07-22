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
            UserDetailRowView(label: "Help Center", onRowTap: {
                guard let url = URL(string: Constants.helpCenter) else { return }
                UIApplication.shared.open(url)
            })
            UserDetailRowView(label: "Terms of Service", onRowTap: {
                guard let url = URL(string: Constants.terms) else { return }
                UIApplication.shared.open(url)
            })
            UserDetailRowView(label: "Privacy Policy", onRowTap: {
                guard let url = URL(string: Constants.privacy) else { return }
                UIApplication.shared.open(url)
            })
        } header: {
            HStack {
                Text("SUPPORT & LEGAL POLICIES")
                    .customFont(style: TypographyStyle.bodyLRegular)
                Spacer()
            }
            .padding(.leading, -20)
        }
        .listSectionSpacing(16)
    }
}
