//
//  EmptyStateView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 10.01.2025.
//

import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        Text("You don’t have any saved messages yet. When you come across important advice or helpful insights, just tap the save icon to keep them here for easy access later")
            .foregroundColor(.gray)
            .font(.headline)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .multilineTextAlignment(.center)
    }
}

