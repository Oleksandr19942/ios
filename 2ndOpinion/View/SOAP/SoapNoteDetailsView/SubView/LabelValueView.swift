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
        (Text(label)
            .foregroundColor(.gray)
         + Text(value)
            .foregroundColor(.black))
        .customFont(style: TypographyStyle.bodyLRegular)
    }
}

#Preview {
    LabelValueView(label: "Label", value: "Value")
}
