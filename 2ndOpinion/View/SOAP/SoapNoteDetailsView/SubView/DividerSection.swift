//
//  DividerSection.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.08.2025.
//

import SwiftUI

struct DividerSection: View {
    var body: some View {
        Divider()
            .frame(height: 1)
            .background(Color(.grey242))
            .padding(.vertical, 4)
    }
}

#Preview {
    DividerSection()
}
