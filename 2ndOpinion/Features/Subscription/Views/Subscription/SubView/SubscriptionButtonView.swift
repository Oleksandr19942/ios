//
//  SubscriptionButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct SubscriptionButtonView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    
    var body: some View {
        Button(action: {
            Task {
                guard let product = subscriptionViewModel.products.first(where: { $0.id == SubscriptionViewModel.ProductID.yearly }) else {
                    print("Yearly product not found")
                    return
                }
                if let currencyCode = product.priceFormatStyle.locale.currency?.identifier {
                    MetaAnalyticsService.shared.logInitiateCheckout(
                        productID: product.id,
                        amount: product.price,
                        currencyCode: currencyCode
                    )
                }
                await subscriptionViewModel.purchase(product: product)
            }
        }) {
            if let product = subscriptionViewModel.products.first(where: { $0.id == SubscriptionViewModel.ProductID.yearly }) {
                Text("\("Subscribe for".localized) \(product.displayPrice)/\(product.subscription?.subscriptionPeriod.unit.localizedString() ?? "period")")
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color.blue43)
                    .cornerRadius(8)
                    .padding(.horizontal, 16)
            }
        }
    }
}

#Preview {
    SubscriptionButtonView()
}
