//
//  EmptyMedicationsPlaceholderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct EmptyMedicationsPlaceholderView: View {
    @Binding var showMenu: Bool
    var onScanTapped: () -> Void
    var onEnterManuallyTapped: () -> Void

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

            ZStack(alignment: .top) {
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

                if showMenu {
                    VStack(spacing: 0) {
                        MedicationMenuRowView(title: "Scan packaging", imageName: "scan") {
                            onScanTapped()
                            showMenu = false
                        }

                        Divider()
                            .frame(height: 0.5)
                            .background(Color.gray.opacity(0.3))

                        MedicationMenuRowView(title: "Enter manually", imageName: "pencil") {
                            onEnterManuallyTapped()
                            showMenu = false
                        }
                    }
                    .frame(width: 250, height: 88)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 4)
                    .padding(.top, 50)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.top, 120)
    }
}

#Preview {
    EmptyMedicationsPlaceholderView(showMenu: .constant(false), onScanTapped: {}, onEnterManuallyTapped: {})
}
