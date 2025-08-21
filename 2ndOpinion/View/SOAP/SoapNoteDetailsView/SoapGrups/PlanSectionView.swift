//
//  PlanSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.08.2025.
//

import SwiftUI

struct PlanSectionView: View {
    let summery: SummeryInChat
    
    var body: some View {
        Group {
            if let referrals = summery.referrals?.compactMap({ $0 }).filter({ !$0.isEmpty }),
               !referrals.isEmpty {
                LabeledListSection(title: "Referrals".localized, items: referrals, showsDivider: true)
            }
            
            if let education = summery.education?.compactMap({ $0 }).filter({ !$0.isEmpty }),
               !education.isEmpty {
                LabeledListSection(title: "Education".localized, items: education, showsDivider: true)
            }
            
            if let interventions = summery.nonPharmacologicInterventions?.compactMap({ $0 }).filter({ !$0.isEmpty }),
               !interventions.isEmpty {
                LabeledListSection(title: "Interventions".localized, items: interventions, showsDivider: false)
            }
        }
    }
}
