//
//  SubscriptionPromoBannerView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.07.2025.
//

import SwiftUI

struct SubscriptionPromoBannerView: View {
    @Binding var showSubscriptionSheet: Bool

    var body: some View {
        Image(._2NdPro)
            .resizable()
            .frame(height: 196)
            .frame(maxWidth: .infinity)
            .clipped()
            .onTapGesture {
                showSubscriptionSheet = true
            }
            .padding(.bottom, 50)
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                    .presentationDragIndicator(.visible)
            }
    }
}
