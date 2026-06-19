//
//  ObjectiveSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.08.2025.
//

import SwiftUI

struct ObjectiveSectionView: View {
    let summary: SummeryInChat

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            vitalsSection
            
//            if let labs = summary.labs?.trimmingCharacters(in: .whitespacesAndNewlines),
//               !labs.isEmpty, labs != "{}" {
//                DividerSection()
//                KeyValueView(input: labs, title: "LabResults".localized)
//                DividerSection()
//            }
            
//            if let imaging = summary.imaging?.trimmingCharacters(in: .whitespacesAndNewlines),
//               !imaging.isEmpty, imaging != "{}" {
//                KeyValueView(input: imaging, title: "Imaging".localized)
//            }
        }
    }

    private var vitalsSection: some View {
//        func formattedValue(for key: String) -> String {
//            func format(_ value: String?, suffix: String) -> String {
//                let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
//                guard !raw.isEmpty else { return "-" }
//                let valueOnly = raw.filter { $0.isNumber || $0 == "." || $0 == "/" }
//                guard !valueOnly.isEmpty else { return "-" }
//                return valueOnly + suffix
//            }
//
//            switch key {
//            case "BP":
//                return format(summary.bloodPressure, suffix: "vitals.unit.mmhg".localized)
//            case "HR":
//                return format(summary.heartRate, suffix: " bpm".localized)
//            case "Temp":
//                return format(summary.bodyTemperature, suffix: " °С")
//            case "Weight":
//                return format(summary.weight, suffix: " kg".localized)
//            default:
//                return "-"
//            }
//        }

        func row(label: String, key: String) -> some View {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .customFont(style: .bodyLRegular)
                    .foregroundStyle(Color.black.opacity(0.56))
                    .frame(width: 160, alignment: .leading)
//                Text(formattedValue(for: key))
//                    .customFont(style: .bodyLRegular)
//                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, 4)
        }

        return VStack(alignment: .leading, spacing: 6) {
            Text("Vitals".localized)
                .padding(.bottom, 4)
                .customFont(style: .bodyLMedium)

            row(label: "vitals.label.bp".localized, key: "BP")
            row(label: "vitals.label.hr".localized, key: "HR")
            row(label: "vitals.label.temp".localized, key: "Temp")
            row(label: "vitals.label.weight".localized, key: "Weight")
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}
