//
//  SoapChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.08.2025.
//

import SwiftUI

struct SoapChatView: View {
    var summary: CustomDataSummaryInChatType?

    var body: some View {
        Group {
            if summary?.isPending == true {
                pendingView
            } else if summary?.isFailed == true {
                failedView
            } else {
                completedView
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(minHeight: 96, alignment: .topLeading)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.black.opacity(0.08), lineWidth: 1)
        )
    }

    private var completedView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(summary?.title ?? "")
                .lineLimit(1)
                .foregroundColor(Color.black.opacity(0.56))
                .truncationMode(.tail)
                .customFont(style: .bodyMRegular)

            Text(summary?.chiefComplaint ?? "soap.note.default".localized)
                .customFont(style: .bodyLMedium)
                .lineLimit(1)
                .truncationMode(.tail)

            if let date = summary?.createdAt {
                Text(date.formatted(date: .abbreviated, time: .omitted))
                    .lineLimit(1)
                    .foregroundColor(Color.black.opacity(0.56))
                    .truncationMode(.tail)
                    .customFont(style: .bodyMRegular)
            }
        }
    }

    private var pendingView: some View {
        VStack(spacing: 12) {
            Text("summary.status.generating".localized)
                .customFont(style: .bodyLMedium)
                .foregroundColor(Color.black.opacity(0.56))

            CustomProgressView()
        }
        .frame(maxWidth: .infinity)
    }

    private var failedView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(.red)
                Text("summary.status.failed".localized)
                    .customFont(style: .bodyLMedium)
                    .foregroundColor(Color.black.opacity(0.86))
            }

            Text("summary.status.failed.subtitle".localized)
                .customFont(style: .bodyMRegular)
                .foregroundColor(Color.black.opacity(0.56))
                .lineLimit(2)
        }
    }
}
