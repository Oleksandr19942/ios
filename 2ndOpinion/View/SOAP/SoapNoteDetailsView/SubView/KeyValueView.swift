//
//  KeyValueView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.08.2025.
//

import SwiftUI

struct KeyValueView: View {
    let input: String
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .customFont(style: TypographyStyle.bodyLMedium)

            if let data = input.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                ForEach(json.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                    HStack(alignment: .top, spacing: 4) {
                        Text("\(key.capitalized):")
                            .customFont(style: TypographyStyle.bodyLRegular)
                            .foregroundColor(.gray)
                        Text(value is NSNull ? "—" : "\(value)")
                            .customFont(style: TypographyStyle.bodyLRegular)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            } else {
                Text(input)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 4)
//        .onAppear {
//            print("\(title) input:", input)
//        }
    }
}
