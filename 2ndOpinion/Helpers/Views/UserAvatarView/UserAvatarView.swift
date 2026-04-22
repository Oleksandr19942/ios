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

struct ExpandableGlassMenu<Content: View, Label: View>: View, Animatable {
    var alignment: Alignment
    var progress: CGFloat
    var labelSize: CGSize = .init(width: 55, height: 55)
    var cornerRadius: CGFloat = 30
    @ViewBuilder var content: Content
    @ViewBuilder var label: Label
    @State private var contentSize: CGSize = .zero

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let widthDiff = contentSize.width - labelSize.width
        let heightDiff = contentSize.height - labelSize.height

        let resolvedWidth = labelSize.width + (widthDiff * contentOpacity)
        let resolvedHeight = labelSize.height + (heightDiff * contentOpacity)
        let isCollapsed = progress <= 0.001

        if #available(iOS 26.0, *) {
            if isCollapsed {
                label
                    .frame(width: labelSize.width, height: labelSize.height)
            } else {
                ZStack(alignment: alignment) {
                    content
                        .compositingGroup()
                        .scaleEffect(contentScale)
                        .blur(radius: 14 * blurProgress)
                        .opacity(contentOpacity)
                        .onGeometryChange(for: CGSize.self) { proxy in
                            proxy.size
                        } action: { newValue in
                            contentSize = newValue
                        }
                        .fixedSize()
                        .frame(width: resolvedWidth, height: resolvedHeight)
                    
                    label
                        .compositingGroup()
                        .blur(radius: 14 * blurProgress)
                        .opacity(1 - labelOpacity)
                        .frame(width: labelSize.width, height: labelSize.height)
                }
                .compositingGroup()
                .clipShape(.rect(cornerRadius: cornerRadius))
                .scaleEffect(
                    x: 1 - (blurProgress * 0.35),
                    y: 1 + (blurProgress * 0.45),
                    anchor: scaleAnchor
                )
                .offset(y: offset * blurProgress)
            }
        } else {
            // Fallback on earlier versions
        }
    }

    private var labelOpacity: CGFloat {
        min(progress / 0.35, 1)
    }

    private var contentOpacity: CGFloat {
        max(progress - 0.35, 0) / 0.65
    }

    private var contentScale: CGFloat {
        guard contentSize.width > 0, contentSize.height > 0 else { return 1 }
        let minAspectScale = min(labelSize.width / contentSize.width, labelSize.height / contentSize.height)
        return minAspectScale + (1 - minAspectScale) * progress
    }

    private var blurProgress: CGFloat {
        progress > 0.5 ? (1 - progress) / 0.5 : progress / 0.5
    }

    private var offset: CGFloat {
        switch alignment {
        case .bottom, .bottomLeading, .bottomTrailing: -80
        case .top, .topLeading, .topTrailing: 80
        default: 0
        }
    }

    private var scaleAnchor: UnitPoint {
        switch alignment {
        case .bottomLeading: .bottomLeading
        case .bottom: .bottom
        case .bottomTrailing: .bottomTrailing
        case .topLeading: .topLeading
        case .top: .top
        case .topTrailing: .topTrailing
        case .leading: .leading
        case .trailing: .trailing
        default: .center
        }
    }
}
