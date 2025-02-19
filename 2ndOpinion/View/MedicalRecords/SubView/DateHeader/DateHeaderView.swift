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
        Text(dateText)
            .font(.system(size: 17, weight: .regular))
            .foregroundColor(.primary)
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.grey242)
    }
}

#Preview {
    DateHeaderView(dateText: "Test")
}
