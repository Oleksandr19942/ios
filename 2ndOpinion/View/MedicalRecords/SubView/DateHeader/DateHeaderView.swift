//
//  DateHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.02.2025.
//

import SwiftUI

struct DateHeaderView: View {
    let dateText: String
    
    var body: some View {
        HStack(alignment: .center) {
            Text(dateText)
                .customFont(style: TypographyStyle.h3Semi)
                .foregroundStyle(Color.black)
            
            Rectangle()
                .fill(Color.grey224)
                .frame(height: 1)
                .padding(.leading, 8)
        }
        .padding(.horizontal)
    }
}

#Preview {
    DateHeaderView(dateText: "Test")
}
