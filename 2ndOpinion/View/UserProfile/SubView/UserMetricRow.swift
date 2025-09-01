//
//  UserMetricRow.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 26.08.2025.
//

import SwiftUI

struct UserMetricRow: View {
    let label: String
    @Binding var value: String
    var onDone: (() -> Void)? = nil
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack {
            Text(label)
            Spacer()
            KeyboardToolbarTextField(
                text: $value,
                placeholder: "title_not_set".localized,
                textColor: .gray,
                onDone: onDone
            )
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 120)
            .focused($isFocused)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = true 
        }
    }
}

