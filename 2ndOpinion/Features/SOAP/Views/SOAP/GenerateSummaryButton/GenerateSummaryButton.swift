//
//  GenerateSummaryButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.10.2025.
//


import SwiftUI

struct GenerateSummaryButton: View {
    var isEnabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Generate summary".localized)
                .customFont(style: .buttonL)
                .foregroundColor(isEnabled ? .white : Color.grey153)
                .frame(width: 188, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isEnabled ? Color.blue43 : Color.grey242)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isEnabled ? Color.clear : Color.grey224, lineWidth: 1)
                )
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.7)
    }
}

#Preview {
    VStack(spacing: 20) {
        GenerateSummaryButton(isEnabled: true) {
            print("Tapped active")
        }

        GenerateSummaryButton(isEnabled: false) {
            print("Tapped inactive")
        }
    }
    .padding()
}
