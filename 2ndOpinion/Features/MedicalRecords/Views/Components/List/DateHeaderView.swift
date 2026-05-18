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
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Constants.ForegroundForegroundPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal)
    }
}

#Preview {
    DateHeaderView(dateText: "Test")
}
