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
            ZStack {
                HStack {
                    Text("No internet connection.")
                        .foregroundColor(Color(hex: "#F03E3E"))
                        .multilineTextAlignment(.center)
                        .padding(.trailing, 16)
                }
            }
        }
        .background(Color.clear)
    }
}

#Preview {
    NetworkErrorLabel()
}
