//
//  LabelValueView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct LabelValueView: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
                .frame(width: 120, alignment: .leading)
            Text(value)
                .foregroundColor(.black)
        }
        .customFont(style: .bodyLRegular)
    }
}

#Preview {
    LabelValueView(label: "Label", value: "Value")
}
