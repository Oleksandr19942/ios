//
//  SubscriptionSheetView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct SubscriptionSheetView: View {
    @Binding var showSheet: Bool
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel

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
                    Task {
                        await subscriptionViewModel.restorePurchases()
                    }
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
                Task {
                    guard let product = subscriptionViewModel.products.first(where: { $0.id == SubscriptionViewModel.ProductID.yearly }) else {
                        print("Yearly product not found")
                        return
                    }
                    await subscriptionViewModel.purchase(product: product)
                }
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

            Text("Auto-renews for $25.99/year until canceled")
                .customFont(style: TypographyStyle.bodyMRegular)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 16)
                .padding(.top, 2)
                .padding(.bottom, 25)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "#F6F6F6").ignoresSafeArea())
        .onChange(of: subscriptionViewModel.isPremiumUser) { newValue in
              if newValue == true {
                  showSheet = false
              }
          }
    }
}


#Preview {
    SubscriptionSheetView(showSheet: .constant(true))
}
