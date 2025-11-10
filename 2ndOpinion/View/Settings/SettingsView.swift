//
//  SettingsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var languageManager = LanguageManager.shared
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var websiteViewModel: WebsiteViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedType: SelectionType? = nil
    
    var body: some View {
        NavigationStack {
        VStack(alignment: .leading) {
            UniversalHeaderView(leftImage: "close_profile", title: "AccountSettings".localized, onLeftTap: {
                dismiss()
            })
            .padding(.top, 24)
            ScrollView{
                VStack(alignment: .leading) {
                    SubscriptionPromoBannerView()
                    SettingsSectionHeaderView(title: "ACCOUNT".localized)
                    UniversalSectionView {
                        UniversalRowView(title: "Email".localized, subtitle: userViewModel.user?.email ?? "") { }
                        UniversalDivider()
                        UniversalRowView(
                            title: SelectionType.language.localizedTitle,
                            subtitle: LanguageManager.shared.displayLanguage(languageManager.currentLanguage),
                            showImage: true
                        ) {
                            selectedType = .language
                        }
                    }
                    
                    SettingsSectionHeaderView(title: "SupportAndLegalPolicies".localized)
                    
                    UniversalSectionView {
                        UniversalRowView(title: "HelpCenter".localized) {
                            open(urlString: Constants.helpCenter)
                        }
                        UniversalDivider()
                        UniversalRowView(title: "TermsOfService".localized) {
                            open(urlString: Constants.terms)
                        }
                        UniversalDivider()
                        UniversalRowView(title: "PrivacyPolicy".localized) {
                            open(urlString: Constants.privacy)
                        }
                    }
                    
                    UniversalSectionView {
                        UniversalRowView(title: "Delete".localized, textColor: .backgroundRed) { }
                    }
                    
                    ProfileVersionView()
                    
                    Spacer()
                }
            }
        }
        .sheet(isPresented: $websiteViewModel.isShowingSheet) {
            if let url = websiteViewModel.selectedURL {
                SafariSheetView(url: url)
            }
        }
        .navigationDestination(item: $selectedType) { type in
            EditUserProfileView(
                selectionType: type,
                initialValue: type == .language ? LanguageManager.shared.displayLanguage(userViewModel.user?.language ?? "") : userViewModel.user?.value(for: type)
            ) { selectedValue in
                Task {
                    await userViewModel.updateUserProfile(for: type, value: selectedValue)
                }
            }
        }
    }
    }
    
    private func open(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        websiteViewModel.openLink(url)
    }
}

#Preview {
    SettingsView()
}
