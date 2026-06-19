//
//  SubjectiveSectionView.swift
//  2ndOpinion
//
//  Created by AI Assistant on 18.02.2026.
//

import SwiftUI

struct SubjectiveSectionView: View {
    @ObservedObject var viewModel: SoapDetailsService

    private func displayLocations(_ raw: String) -> String {
        let parts = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        if parts.contains(where: { $0.hasPrefix("location.") }) {
            return parts.map { $0.localized }.joined(separator: ", ")
        }
        return raw
    }

    private func displaySensation(_ raw: String) -> String {
        let parts = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        if parts.contains(where: { $0.hasPrefix("sensation.") }) {
            return parts.map { $0.localized }.joined(separator: ", ")
        }
        return raw
    }

    private func displaySeverity(_ raw: String) -> String {
        if raw.hasPrefix("severity.") {
            return raw.localized
        }
        return raw
    }

    private func displayTimePattern(_ raw: String) -> String {
        let parts = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let keys = parts.filter { $0.hasPrefix("time_pattern.") || $0.hasPrefix("time_duration.") || $0.hasPrefix("time_frequency.") }
        if keys.count == parts.count {
            return parts.map { $0.localized }.joined(separator: ", ")
        }
        return raw
    }

    var body: some View {
        Group {
//            if let chief = viewModel.currentSummary.chiefComplaint,
//               viewModel.hasValidData(chief) {
//                Text("ChiefComplaint".localized)
//                    .customFont(style: .bodyLMedium)
//                Text(chief)
//                    .padding(.top, 4)
//                    .customFont(style: .bodyLRegular)
//                DividerSection()
//                    .padding(.vertical, 8)
//            }
//            
//            if let onset = viewModel.currentSummary.onset,
//               viewModel.hasValidData(onset) {
//                Text("Onset".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(displayLocations(onset))
//                    .customFont(style: .bodyLRegular)
//            }
//            
//            if let location = viewModel.currentSummary.locations,
//               viewModel.hasValidData(location) {
//                Text("Location".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(displayLocations(location))
//                    .customFont(style: .bodyLRegular)
//            }
//            
//            if let sensation = viewModel.currentSummary.sensaion,
//               viewModel.hasValidData(sensation) {
//                Text("Sensation".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(displaySensation(sensation))
//                    .customFont(style: .bodyLRegular)
//            }
//            
//            if let timePattern = viewModel.currentSummary.timePattern,
//               viewModel.hasValidData(timePattern) {
//                Text("Time pattern".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(displayTimePattern(timePattern))
//                    .customFont(style: .bodyLRegular)
//            }
//            
//            if let timePattern = viewModel.currentSummary.duration,
//               viewModel.hasValidData(timePattern) {
//                Text("Duration".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(displayTimePattern(timePattern))
//                    .customFont(style: .bodyLRegular)
//            }
//            
//            if let timePattern = viewModel.currentSummary.frequency,
//               viewModel.hasValidData(timePattern) {
//                Text("Frequency".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(displayTimePattern(timePattern))
//                    .customFont(style: .bodyLRegular)
//            }
//            
//            if let severity = viewModel.currentSummary.saverity,
//               viewModel.hasValidData(severity) {
//                Text("Severity".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(displaySeverity(severity))
//                    .customFont(style: .bodyLRegular)
//            }
//            
//            if let aggravating = viewModel.currentSummary.aggravatingFactors,
//               viewModel.hasValidData(aggravating) {
//                Text("Aggravating factors".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                
//                let aggravatingItems = aggravating
//                    .split(separator: ",")
//                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
//                    .filter { !$0.isEmpty }
//                
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(aggravatingItems, id: \.self) { item in
//                        Text("• \(item)")
//                            .customFont(style: .bodyLRegular)
//                    }
//                }
//                .padding(.top, 4)
//            }
//            
//            if let relieving = viewModel.currentSummary.relievingFactors,
//               viewModel.hasValidData(relieving) {
//                Text("Relieving factors".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                
//                let relievingItems = relieving
//                    .split(separator: ",")
//                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
//                    .filter { !$0.isEmpty }
//                
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(relievingItems, id: \.self) { item in
//                        Text("• \(item)")
//                            .customFont(style: .bodyLRegular)
//                    }
//                }
//                .padding(.top, 4)
//                
//                DividerSection()
//                    .padding(.top, 8)
//            }
//            
//            if let associated = viewModel.currentSummary.associatedSymptoms,
//               viewModel.hasValidData(associated) {
//                Text("Associated symptoms".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                
//                let associatedItems = associated
//                    .split(separator: ",")
//                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
//                    .filter { !$0.isEmpty }
//                
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(associatedItems, id: \.self) { item in
//                        Text("• \(item)")
//                            .customFont(style: .bodyLRegular)
//                    }
//                }
//                .padding(.top, 4)
//            }
//            
//            if let comments = viewModel.currentSummary.additionalComments?
//                .compactMap({ $0 })
//                .filter({ viewModel.hasValidData($0) }),
//               !comments.isEmpty {
//                DividerSection()
//                    .padding(.top, 8)
//                Text("AdditionalComments".localized)
//                    .padding(.top, 8)
//                    .customFont(style: .bodyLMedium)
//                Text(comments.joined(separator: "\n• "))
//                    .customFont(style: .bodyLRegular)
//            }
        }
    }
}
