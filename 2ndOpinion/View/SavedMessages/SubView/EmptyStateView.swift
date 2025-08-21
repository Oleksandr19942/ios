//
//  EmptyStateView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 10.01.2025.
//

import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        Text("NoSavedMessages".localized)
            .foregroundColor(.gray)
            .font(.headline)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .multilineTextAlignment(.center)
    }
}

