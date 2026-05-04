//
//  ApplyButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.06.2025.
//

import SwiftUI

struct ApplyButton: View {
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Apply".localized)
                .customFont(style: .bodyLRegular)
                .foregroundColor(isEnabled ? .white : .gray)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isEnabled ? Color.blue43 : Color.grey224)
                .glassCardStyle(cornerRadius: 22)
        }
        .padding(.bottom, 8)
        .disabled(!isEnabled)
    }
}

#Preview {
    ApplyButton(isEnabled: true, action: { })
}
