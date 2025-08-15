//
//  SoapChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.08.2025.
//

import SwiftUI

struct SoapChatView: View {
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    var summary: customSummaryInChatType?
    @State private var progress: CGFloat = 0.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(summary?.title ??  "")
                .customFont(style: TypographyStyle.bodyLMedium)
            
            HStack(spacing: 4) {
                if let date = summary?.createdAt?.foundationDate  {
                    Text(date.formatted(date: .abbreviated, time: .omitted))
                        .customFont(style: TypographyStyle.bodyMRegular)
                        .foregroundColor(.gray)
                }
            }
            
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.gray.opacity(0.1))
                    .frame(height: 6)
                
                Capsule()
                    .fill(Color.black)
                    .scaleEffect(x: progress, y: 1, anchor: .leading)
                    .animation(.linear(duration: 8), value: progress)
            }
        }
        .padding()
        .frame(height: 78)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.grey224, lineWidth: 1)
        )
        .onAppear {
            progress = 1.0
        }
    }
}

