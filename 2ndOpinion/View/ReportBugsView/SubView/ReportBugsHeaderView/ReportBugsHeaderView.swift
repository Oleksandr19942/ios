//
//  ReportBugsHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.04.2026.
//

import SwiftUI

struct ReportBugsHeaderView: View {
    let onClose: () -> Void

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(.closeAccount)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.black)
                    .padding(8)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("Report a bug".localized)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.black)

            Spacer()

            Color.clear
                .frame(width: 40, height: 40)
        }
    }
}
