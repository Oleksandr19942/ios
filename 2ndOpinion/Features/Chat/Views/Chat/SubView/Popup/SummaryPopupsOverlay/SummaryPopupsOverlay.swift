//
//  SummaryPopupsOverlay.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct SummaryPopupsOverlay: View {
    @ObservedObject var summaryViewModel: SummaryViewModel

    var body: some View {
        Group {
            if summaryViewModel.showSummaryPopupUnavailable {
                SummaryPopOpView(style: .unavailable, isShown: $summaryViewModel.showSummaryPopupUnavailable)
            }
            if summaryViewModel.showSummaryPopupInformation {
                SummaryPopOpView(style: .information, isShown: $summaryViewModel.showSummaryPopupInformation)
            }
        }
    }
}
