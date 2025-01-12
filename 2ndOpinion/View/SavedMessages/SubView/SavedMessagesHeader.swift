//
//  SavedMessagesHeader.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 12.01.2025.
//

import SwiftUI

struct SavedMessagesHeader: View {
    var isSearchActive: Bool

    var body: some View {
        Group {
            if !isSearchActive {
                Text("Saved Messages")
                    .font(.headline)
                    .foregroundColor(.black)
                    .allowsHitTesting(false)
            }
        }
    }
}
