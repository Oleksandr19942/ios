//
//  SoapChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.08.2025.
//

import SwiftUI

struct SoapChatView: View {
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    var summary: CustomDataSummaryInChatType?
    
    var body: some View {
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
            
            if let date = summary?.createdAt  {
                Text(date.formatted(date: .abbreviated, time: .omitted))
                    .lineLimit(1)
                    .foregroundColor(Color.black.opacity(0.56))
                    .truncationMode(.tail)
                    .customFont(style: .bodyMRegular)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: 96, alignment: .topLeading)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.black.opacity(0.08), lineWidth: 1)
        )
    }
}

