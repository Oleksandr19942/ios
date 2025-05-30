//
//  TabSelectorView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.05.2025.
//

import SwiftUI

struct TabSelectorView: View {
    let tabs: [String]
    @Binding var selectedIndex: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: 24) {
                ForEach(0..<tabs.count, id: \.self) { index in
                    VStack(spacing: 4) {
                        Text(tabs[index])
                            .foregroundColor(selectedIndex == index ? .black : .gray)
                            .onTapGesture {
                                withAnimation {
                                    selectedIndex = index
                                }
                            }
                        Capsule()
                            .fill(selectedIndex == index ? Color.blue : Color.clear)
                            .frame(height: 2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 2)
                            .frame(width: textWidth(for: tabs[index]))
                    }
                }
            }
            .padding()
        }
    }

    private func textWidth(for text: String) -> CGFloat {
        return CGFloat(text.count * 8 + 8)
    }
}
