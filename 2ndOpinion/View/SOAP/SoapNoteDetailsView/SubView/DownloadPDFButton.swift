//
//  DownloadPDFButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct DownloadPDFButton: View {
    var action: () -> Void

    var body: some View {
        Button("Download as PDF", action: action)
            .customFont(style: TypographyStyle.buttonL)
            .frame(width: 140, height: 44)
            .background(Color.white)
            .foregroundColor(.primary)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
            )
            .frame(maxWidth: .infinity, alignment: .center)
    }
}

#Preview {
    DownloadPDFButton(action: { })
}
