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
    let namespace: Namespace.ID
    let heroID: String

    init(
        isShown: Binding<Bool>,
        namespace: Namespace.ID,
        heroID: String = "accountOverlayHero"
    ) {
        self._isShown = isShown
        self.namespace = namespace
        self.heroID = heroID
    }

    var body: some View {
        ZStack {
            if isShown {
                Rectangle()
                    .fill(Color.black.opacity(0.001))
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture { withAnimation(.spring()) { isShown = false } }
            }

            VStack {
                if isShown {
                    accountView
                        .transition(
                            .scale(scale: 0.01, anchor: UnitPoint(x: 0.9, y: 0.15))
                            .combined(with: .opacity)
                        )
                }
                Spacer()
            }
            .allowsHitTesting(isShown)
        }
        .sheet(isPresented: $navigationManager.showSettingsView) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $navigationManager.showChildProfile) {
            ChildProfile()
        }
    }

    @ViewBuilder
    private var accountView: some View {
        if #available(iOS 26.0, *) {
            AccountView(isPresented: $isShown)
                .shadow(color: .black.opacity(0.116), radius: 8, x: 2.4, y: 0.8)
                .glassEffectID(heroID, in: namespace)
        } else {
            AccountView(isPresented: $isShown)
                .shadow(color: .black.opacity(0.116), radius: 8, x: 2.4, y: 0.8)
        }
    }
}
