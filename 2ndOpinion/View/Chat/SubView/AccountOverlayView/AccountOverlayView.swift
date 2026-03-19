//
//  AccountOverlayView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct AccountOverlayView: View {
    @Binding var isShown: Bool
    @EnvironmentObject var navigationManager: NavigationManager

    var body: some View {
        ZStack {
            if isShown {
                Rectangle()
                    .fill(Color.black.opacity(0.001))
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture { withAnimation(.spring()) { isShown = false } }

                VStack {
                    AccountView(isPresented: $isShown)
                        .shadow(color: .black.opacity(0.116), radius: 8, x: 2.4, y: 0.8)
                        .opacity(isShown ? 1 : 0)
                        .animation(.easeInOut(duration: 0.45), value: isShown)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $navigationManager.showSettingsView) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $navigationManager.showChildProfile) {
            ChildProfile()
        }
    }
}
