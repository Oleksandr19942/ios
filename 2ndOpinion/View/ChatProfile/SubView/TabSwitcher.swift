//
//  TabSwitcher.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 06.02.2025.
//

import SwiftUI

struct TabSwitcher: View {
    @Binding var selectedTab: Int
    var tabTitles: [String] = ["About", "Documents"]
    var selectedColor: Color = .blue43
    var unselectedColor: Color = .black

    var body: some View {
        HStack {
            ForEach(0..<tabTitles.count, id: \.self) { index in
                Text(tabTitles[index])
                    .font(.system(size: 15))
                    .bold()
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .onTapGesture {
                        selectedTab = index
                    }
                    .foregroundColor(selectedTab == index ? selectedColor : unselectedColor)
            }
            Spacer()
        }
    }
}
