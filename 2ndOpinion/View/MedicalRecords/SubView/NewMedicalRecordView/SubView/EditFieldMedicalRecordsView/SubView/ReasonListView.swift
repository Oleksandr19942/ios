//
//  ReasonListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct ReasonListView: View {
    let reasons: [String]
    @Binding var selectedReason: String?
    @Binding var text: String
    var placeholder: String
    @FocusState var isTextFieldFocused: Bool
    
    var body: some View {
        List {
            ForEach(reasons.indices, id: \.self) { index in
                let reason = reasons[index]
                Button(action: { selectedReason = reason
                    if reason != "Other".localized {
                        text = reason
                    } else {
                        text = ""
                    }
                }) {
                    HStack {
                        Text(reason)
                            .customFont(style: .bodyLRegular)
                        Spacer()
                        if reason == selectedReason {
                            Image(systemName: "checkmark")
                                .foregroundColor(Color.blue43)
                        }
                    }
                }
                .listRowSeparator(index == 0 ? .hidden : .automatic, edges: .top)
                .listRowSeparator(index == reasons.count - 1 ? .hidden : .visible, edges: .bottom)
            }
            
            if selectedReason == "Other".localized {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text("Description".localized)
                            .customFont(style: TypographyStyle.bodySMedium)
                        Text("(min 10 characters)".localized)
                            .customFont(style: TypographyStyle.bodySMedium)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 4)
                    .padding(.vertical, 2)
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    TextField(placeholder, text: $text)
                        .customFont(style: .bodyLRegular)
                        .foregroundColor(.black)
                        .tint(.black)
                        .onChange(of: text) { newValue in
                            text = newValue.limit(64)
                        }
                        .padding(.horizontal)
                        .frame(height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.grey242, lineWidth: 1)
                        )
                        .padding(.horizontal)
                        .focused($isTextFieldFocused)
                    
                    Text("DescribeReason".localized)
                        .customFont(style: TypographyStyle.bodyMRegularLH)
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                }
                .padding(.top, 12)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(PlainListStyle())
    }
}
