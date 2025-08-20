//
//  ObjectiveSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.08.2025.
//

import SwiftUI

struct ObjectiveSectionView: View {
    let summery: SummeryInChat

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let vitals = summery.vitals?.trimmingCharacters(in: .whitespacesAndNewlines),
               !vitals.isEmpty, vitals != "{}" {
                KeyValueView(input: vitals, title: "Vitals".localized)
                DividerSection()
            }
            
            if let labs = summery.labs?.trimmingCharacters(in: .whitespacesAndNewlines),
               !labs.isEmpty, labs != "{}" {
                KeyValueView(input: labs, title: "LabResults".localized)
                DividerSection()
            }
            
            if let imaging = summery.imaging?.trimmingCharacters(in: .whitespacesAndNewlines),
               !imaging.isEmpty, imaging != "{}" {
                KeyValueView(input: imaging, title: "Imaging".localized)
            }
        }
    }
}
