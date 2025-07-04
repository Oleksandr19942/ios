//
//  SubscriptionSheetView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct SubscriptionSheetView: View {
    @Binding var showSheet: Bool

    var body: some View {
        VStack {
            HStack {
                Button(action: {
                    showSheet = false
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.blue43)
                        .padding(16)
                }

                Spacer()

                Button(action: {
   
                }) {
                    Text("Restore")
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(.blue43)
                        .padding(.trailing, 16)
                }
            }
            .padding(.top, 16)

            Image(.paywall)
                .resizable()
                .scaledToFit()

                .clipped()

            Spacer()

            Button(action: {
            
            }) {
                Text("Subscribe")
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color.blue43)
                    .cornerRadius(8)
                    .padding(.horizontal, 16)
            }

            Text("Auto-revews for $XX.XX/month until canceled")
                .customFont(style: TypographyStyle.bodyMRegular)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 16)
                .padding(.top, 2)
                .padding(.bottom, 25)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "#F6F6F6").ignoresSafeArea())
    }
}

#Preview {
    SubscriptionSheetView(showSheet: .constant(true))
}
