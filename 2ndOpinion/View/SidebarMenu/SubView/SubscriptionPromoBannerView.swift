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
        GeometryReader { geometry in
            Image(._2NdPro)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: geometry.size.width, height: 196)
                .onTapGesture {
                    showSubscriptionSheet = true
                }
                .sheet(isPresented: $showSubscriptionSheet) {
                    SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                        .presentationDragIndicator(.visible)
                }
        }
        .frame(height: 196)
    }
}
