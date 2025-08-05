//
//  HistoryTextView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct HistoryTextView: View {
    let input: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(parseHistoryComponents(from: input), id: \.self) { pair in
                HStack(alignment: .top, spacing: 4) {
                    Text("\(pair.key):")
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(Color.gray)

                    Text(pair.value)
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .padding(.leading, 4)
                   
                }
            }
        }
    }

    private func parseHistoryComponents(from input: String) -> [KeyValuePair] {
        let components = input.components(separatedBy: ",")
        var results: [KeyValuePair] = []

        for part in components {
            let trimmed = part.trimmingCharacters(in: .whitespaces)
            if let range = trimmed.range(of: ":") {
                let key = String(trimmed[..<range.lowerBound])
                let value = String(trimmed[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                results.append(KeyValuePair(key: key, value: value))
            } else {
                results.append(KeyValuePair(key: "", value: trimmed))
            }
        }

        return results
    }

    struct KeyValuePair: Hashable {
        let key: String
        let value: String
    }
}
