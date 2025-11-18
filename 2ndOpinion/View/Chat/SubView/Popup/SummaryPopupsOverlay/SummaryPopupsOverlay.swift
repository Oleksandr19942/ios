//
//  SummaryPopupsOverlay.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct SummaryPopupsOverlay: View {
    @ObservedObject var summeryViewModel: SummeryViewModel

    var body: some View {
        Group {
            if summeryViewModel.showSummaryPopupUnavailable {
                SummaryPopOpView(style: .unavailable, isShown: $summeryViewModel.showSummaryPopupUnavailable)
            }
            if summeryViewModel.showSummaryPopupInformation {
                SummaryPopOpView(style: .information, isShown: $summeryViewModel.showSummaryPopupInformation)
            }
        }
    }
}
