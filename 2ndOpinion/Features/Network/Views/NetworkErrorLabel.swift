//
//  NetworkErrorLabel.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 10.11.2024.
//

import SwiftUI

struct NetworkErrorLabel: View {
    var body: some View {
        VStack {
            Text("NoInternetConnection".localized)
                .foregroundColor(Color(hex: "#F03E3E"))
                .multilineTextAlignment(.center)
                .padding()
                .background(Color.white.opacity(0.9))
                .cornerRadius(8)
                .shadow(radius: 4)
        }
        .padding()
        .background(Color.clear)
    }
}

#Preview {
    NetworkErrorLabel()
}
