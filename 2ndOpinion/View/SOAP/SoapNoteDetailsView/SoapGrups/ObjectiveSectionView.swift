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
            vitalsSection
            
            if let labs = summery.labs?.trimmingCharacters(in: .whitespacesAndNewlines),
               !labs.isEmpty, labs != "{}" {
                DividerSection()
                KeyValueView(input: labs, title: "LabResults".localized)
                DividerSection()
            }
            
            if let imaging = summery.imaging?.trimmingCharacters(in: .whitespacesAndNewlines),
               !imaging.isEmpty, imaging != "{}" {
                KeyValueView(input: imaging, title: "Imaging".localized)
            }
        }
    }

    private var vitalsSection: some View {
        func formattedValue(for key: String) -> String {
            func format(_ value: String?, suffix: String) -> String {
                let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard !trimmed.isEmpty else { return "-" }
                return trimmed + suffix
            }

            switch key {
            case "BP":
                return format(summery.bloodPressure, suffix: " mmHg")
            case "HR":
                return format(summery.heartRate, suffix: " bpm".localized)
            case "Temp":
                return format(summery.bodyTemperature, suffix: " °С")
            case "Weight":
                let raw = summery.weight?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let numeric = raw.split(separator: " ", maxSplits: 1).first.map(String.init) ?? raw
                return format(numeric, suffix: " kg".localized)
            default:
                return "-"
            }
        }

        func row(label: String, key: String) -> some View {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .customFont(style: .bodyLRegular)
                    .foregroundStyle(Color.black.opacity(0.56))
                    .frame(width: 160, alignment: .leading)
                Text(formattedValue(for: key))
                    .customFont(style: .bodyLRegular)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, 4)
        }

        return VStack(alignment: .leading, spacing: 6) {
            Text("Vitals".localized)
                .padding(.bottom, 4)
                .customFont(style: .bodyLMedium)

            row(label: "BP", key: "BP")
            row(label: "HR", key: "HR")
            row(label: "Temp", key: "Temp")
            row(label: "Weight", key: "Weight")
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}
