//
//  AssessmentSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.08.2025.
//

import SwiftUI

struct AssessmentSectionView: View {
    let summery: SummeryInChat
    
    var body: some View {
        Group {
            if let summary = summery.summaryOfKeyFindings?.compactMap({ $0 }).filter({ !$0.isEmpty }),
               !summary.isEmpty {
                LabeledListSection(title: "Summary of key findings".localized, items: summary, showsDivider: true)
            }
            
            if let primary = summery.primaryDiagnosis, !primary.isEmpty {
                Text("PrimaryDiagnosis".localized)
                    .padding(.bottom, 4)
                    .customFont(style: .bodyLMedium)
                Text(primary)
                    .customFont(style: .bodyLRegular)
                DividerSection()
                    .padding(.vertical, 8)
            }
            
            if let diffs = summery.differentialDiagnoses?.compactMap({ $0 }).filter({ !$0.isEmpty }),
               !diffs.isEmpty {
                LabeledListSection(title: "DifferentialDiagnoses".localized, items: diffs, showsDivider: false)
            }
        }
    }
}
