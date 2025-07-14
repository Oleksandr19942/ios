//
//  EmptyMedicationsPlaceholderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct EmptyMedicationsPlaceholderView: View {
    @Binding var showMenu: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            Image(.pills)
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
            
            Text("No medications added")
                .customFont(style: TypographyStyle.h3Semi)
            
            Text("Add medications you consume that might affect your health condition.")
                .customFont(style: TypographyStyle.bodyLRegular)
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding(.horizontal)
            
            Button("Add medications") {
                withAnimation {
                    showMenu.toggle()
                }
            }
            .customFont(style: TypographyStyle.bodyLRegular)
            .frame(width: 171, height: 44)
            .background(Color.blue43)
            .foregroundColor(.white)
            .cornerRadius(12)
            .font(.headline)
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.top, 120)
    }
}

#Preview {
    EmptyMedicationsPlaceholderView(showMenu: .constant(false))
}
