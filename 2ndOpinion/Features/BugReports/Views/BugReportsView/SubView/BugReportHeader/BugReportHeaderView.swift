//
//  BugReportHeaderView.swift
//  2ndOpinion
//

import SwiftUI

struct BugReportHeaderView: View {
    let onClose: () -> Void

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(.closeAccount)
                    .renderingMode(.template)
                    .foregroundStyle(Color.primary)
                    .frame(width: 24, height: 24)
                    .padding(10)
                    .background(
                        Circle()
                            .fill(Color.black.opacity(0.04))
                    )
            }
            .buttonStyle(.plain)

            Spacer()

            Text("Report a bug".localized)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.primary)

            Spacer()

            Color.clear
                .frame(width: 44, height: 44)
        }
    }
}
