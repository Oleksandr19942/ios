//
//  UserAvatarView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.11.2025.
//

import SwiftUI

struct UserAvatarView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject private var navigationManager: NavigationManager
    var size: CGFloat = 36
    var showsAccountMenu: Bool = false
    @State private var menuProgress: CGFloat = 0
    @State private var cachedAvatarImage: UIImage?
    @State private var cachedInitials: String = ""
    
    private var accountMenuBinding: Binding<Bool> {
        Binding(
            get: { navigationManager.showAccountView },
            set: { isPresented in
                navigationManager.showAccountView = isPresented
                withAnimation(.snappy(duration: 0.55, extraBounce: 0.05)) {
                    menuProgress = isPresented ? 1 : 0
                }
            }
        )
    }

    var body: some View {
        if showsAccountMenu {
            ZStack(alignment: .topTrailing) {
                if navigationManager.showAccountView {
                    Color.black.opacity(0.001)
                        .contentShape(Rectangle())
                        .frame(width: 4000, height: 4000)
                        .onTapGesture {
                            accountMenuBinding.wrappedValue = false
                        }
                }

                ExpandableGlassMenu(alignment: .topTrailing, progress: menuProgress, labelSize: .init(width: 44, height: 44)) {
                    AccountView(isPresented: accountMenuBinding)
                        .frame(width: UIScreen.main.bounds.width - 32, alignment: .trailing)
                } label: {
                    menuLabelButton
                }
                .zIndex(1)
            }
            .frame(width: 44, height: 44, alignment: .topTrailing)
            .zIndex(999)
            .onChange(of: navigationManager.showAccountView) { _, isPresented in
                withAnimation(.snappy(duration: 0.55, extraBounce: 0.05)) {
                    menuProgress = isPresented ? 1 : 0
                }
            }
            .onAppear(perform: refreshAvatarCache)
            .onChange(of: userViewModel.activeAccount?.avatar) { _, _ in
                refreshAvatarCache()
            }
            .onChange(of: userViewModel.activeAccount?.initials) { _, _ in
                refreshAvatarCache()
            }
        } else {
            avatarContent
                .onAppear(perform: refreshAvatarCache)
                .onChange(of: userViewModel.activeAccount?.avatar) { _, _ in
                    refreshAvatarCache()
                }
                .onChange(of: userViewModel.activeAccount?.initials) { _, _ in
                    refreshAvatarCache()
                }
        }
    }

    private var menuLabelButton: some View {
        UniversalCircleButton(action: {
            accountMenuBinding.wrappedValue.toggle()
        }, size: 44) {
            avatarContent
                .frame(width: size, height: size)
        }
    }

    @ViewBuilder
    private var avatarContent: some View {
        Group {
            if let cachedAvatarImage {
                Image(uiImage: cachedAvatarImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Text(cachedInitials)
                        .foregroundColor(.grey153)
                        .customFont(style: .bodyLRegular)
                }
                .frame(width: size, height: size)
            }
        }
    }

    private func refreshAvatarCache() {
        cachedAvatarImage = userViewModel.activeAccount?.avatar?.toImage()
        cachedInitials = userViewModel.activeAccount?.initials ?? ""
    }
}
