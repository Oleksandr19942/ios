//
//  ReportBugsSendButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.04.2026.
//

import SwiftUI

struct ReportBugsSendButtonView: View {
    let isSubmitting: Bool
    let isSendEnabled: Bool
    let isUserAvailable: Bool
    let onSend: () -> Void

    var body: some View {
        Button(action: onSend) {
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(isSendEnabled ? Color.blue43 : Color.black.opacity(0.04))

                if isSubmitting {
                    CustomProgressView()
                } else {
                    Text("Send".localized)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(isSendEnabled ? Color.white : Color.black.opacity(0.32))
                }
            }
            .frame(height: 44)
        }
        .buttonStyle(.plain)
        .disabled(!isSendEnabled || !isUserAvailable)
    }
}
