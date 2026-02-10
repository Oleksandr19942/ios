//
//  LabeledTextEditor.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.02.2026.
//

import SwiftUI

struct LabeledTextEditor: View {
    let title: String
    @Binding var text: String
    var isList: Bool = false
    
    @State private var dynamicHeight: CGFloat = 20
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .customFont(style: .bodyLMedium)
            ZStack(alignment: .topLeading) {
                Text(text.isEmpty ? " " : text)
                    .customFont(style: .bodyMRegular)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 4)
                    .background(
                        GeometryReader { proxy in
                            Color.clear
                                .onAppear {
                                    dynamicHeight = max(20, proxy.size.height + 4)
                                }
                                .onChange(of: text) {
                                    dynamicHeight = max(20, proxy.size.height + 4)
                                }
                        }
                    )
                    .opacity(0)
                
                TextEditor(text: $text)
                    .frame(minHeight: dynamicHeight, maxHeight: dynamicHeight)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.black.opacity(0.08), lineWidth: 1)
                    )
            }
            
        }
    }
}
