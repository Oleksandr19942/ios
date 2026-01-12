//
//  MessageActionButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.01.2026.
//

import SwiftUI

struct MessageActionButton: View {
    let imageName: ImageResource
    let action: () -> Void
    var isDisabled: Bool = false
    
    var body: some View {
        Button(action: action) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
                .padding(4)
        }
        .frame(width: 44, height: 44)
        .contentShape(Rectangle())
        .disabled(isDisabled)
    }
}

#Preview {
    MessageActionButton(imageName: .send, action: {})
}
