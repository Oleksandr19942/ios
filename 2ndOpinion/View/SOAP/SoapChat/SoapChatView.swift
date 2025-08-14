//
//  SoapChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.08.2025.
//

import SwiftUI

struct SoapChatView: View {
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    let summary: String?
    @State private var progress: CGFloat = 0.0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SOAP Notes #1")
                .customFont(style: TypographyStyle.bodyLMedium)

            HStack(spacing: 4) {
                Text("Jul 25, 2025")
                Text("•")
                Text("5min left")
            }
            .customFont(style: TypographyStyle.bodyMRegular)
            .foregroundColor(.gray)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 6)

                    Capsule()
                        .fill(Color.black)
                        .frame(width: geo.size.width * progress, height: 6)
                        .animation(.linear(duration: 5), value: progress)
                }
            }
            .frame(height: 6)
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

#Preview {
    SoapChatView(summary: "")
}
