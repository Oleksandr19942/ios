//
//  AnimatedSideBar.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 02.06.2024.
//

import SwiftUI

public struct AnimatedSideBar<Content: View, MenuView: View, Background: View>: View {
    var rotatesWhenExpands: Bool = true
    var disableInteraction: Bool = true
    var movesContentWithMenu: Bool = true
    var sideMenuWidth: CGFloat = 200
    var cornerRadius: CGFloat = 25
    var onSwipeLeft: (() -> Void)?
    
    @Binding var showMenu: Bool
    
    @ViewBuilder var content: (UIEdgeInsets) -> Content
    @ViewBuilder var menuView: (UIEdgeInsets) -> MenuView
    @ViewBuilder var background: Background
    
    @GestureState private var isDragging: Bool = false
    @State private var offsetX: CGFloat = 0
    @State private var lastOffsetX: CGFloat = 0
    @State private var overlayDragTranslation: CGFloat = 0
    @State private var cachedSafeArea: UIEdgeInsets = .zero
    
    private var progress: CGFloat {
        max(min(offsetX / max(sideMenuWidth, 1), 1), 0)
    }
    
    private var overlayMenuOffset: CGFloat {
        let baseOffset = showMenu ? 0 : -sideMenuWidth
        return max(-sideMenuWidth, min(0, baseOffset + overlayDragTranslation))
    }
    
    private var overlayProgress: CGFloat {
        max(min(1 + (overlayMenuOffset / max(sideMenuWidth, 1)), 1), 0)
    }
    
    private var overlayAnimation: Animation {
        .interactiveSpring(response: 0.42, dampingFraction: 0.9, blendDuration: 0.15)
    }
    
    public var body: some View {
        ZStack(alignment: .leading) {
            if movesContentWithMenu {
                movingContentLayout
            } else {
                overlayContentLayout
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        .gesture(dragGesture)
        .onAppear {
            if cachedSafeArea == .zero {
                cachedSafeArea = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
                    .keyWindow?.safeAreaInsets ?? .zero
            }
        }
        .onChange(of: showMenu) { _, newValue in
            guard movesContentWithMenu else { return }
            let targetOffset = newValue ? sideMenuWidth : 0
            guard abs(offsetX - targetOffset) > 0.5 else { return }
            withAnimation(.easeInOut(duration: 0.3)) {
                if newValue {
                    showSideBar()
                } else {
                    reset()
                }
            }
        }
        .onChange(of: sideMenuWidth) { newWidth in
            if movesContentWithMenu {
                withAnimation(.easeInOut(duration: 0.32)) {
                    if showMenu {
                        applyOffset(newWidth)
                    } else {
                        applyOffset(min(offsetX, newWidth))
                    }
                }
            } else {
                overlayDragTranslation = max(min(overlayDragTranslation, newWidth), -newWidth)
            }
        }
        .background(background)
        .ignoresSafeArea()
    }
    
    @ViewBuilder
    private var movingContentLayout: some View {
        menuView(cachedSafeArea)
            .frame(width: sideMenuWidth)
            .offset(x: -sideMenuWidth * (1 - progress))
            .zIndex(0)
        
        content(cachedSafeArea)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .zIndex(1)
            .overlay {
                if disableInteraction && progress > 0 {
                    dimmedOverlay(opacity: progress * 0.5)
                }
            }
            .mask {
                RoundedRectangle(cornerRadius: progress * cornerRadius)
            }
            .scaleEffect(rotatesWhenExpands ? 1 - (progress * 0.1) : 1, anchor: .trailing)
            .rotation3DEffect(
                .init(degrees: rotatesWhenExpands ? (progress * -15) : 0),
                axis: (x: 0, y: 1, z: 0)
            )
            .offset(x: offsetX)
    }
    
    @ViewBuilder
    private var overlayContentLayout: some View {
        content(cachedSafeArea)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .zIndex(0)
        
        if disableInteraction {
            dimmedOverlay(opacity: overlayProgress * 0.5)
                .zIndex(1)
                .animation(overlayAnimation, value: showMenu)
        }
        
        menuView(cachedSafeArea)
            .frame(width: sideMenuWidth)
            .offset(x: overlayMenuOffset)
            .zIndex(2)
            .animation(overlayAnimation, value: showMenu)
    }
    
    private func dimmedOverlay(opacity: CGFloat) -> some View {
        Rectangle()
            .fill(.black.opacity(opacity))
            .allowsHitTesting(opacity > 0.001)
            .onTapGesture {
                withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                    reset()
                }
            }
    }
    
    var dragGesture: some Gesture {
        DragGesture()
            .updating($isDragging) { _, out, _ in out = true }
            .onChanged { value in
                if movesContentWithMenu {
                    guard value.startLocation.x > 10 else { return }
                    let translationX = isDragging ? max(min(value.translation.width + lastOffsetX, sideMenuWidth), 0) : 0
                    applyOffset(translationX)
                } else {
                    if showMenu {
                        overlayDragTranslation = max(min(value.translation.width, 0), -sideMenuWidth)
                    } else {
                        guard value.startLocation.x > 10 else { return }
                        overlayDragTranslation = max(min(value.translation.width, sideMenuWidth), 0)
                    }
                }
            }
            .onEnded { value in
                if movesContentWithMenu {
                    guard value.startLocation.x > 10 else { return }
                    withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                        let velocityX = value.velocity.width / 8
                        let total = velocityX + offsetX
                        if total > (sideMenuWidth * 0.6) {
                            showSideBar()
                            onSwipeLeft?()
                        } else {
                            reset()
                        }
                    }
                } else {
                    let velocityX = value.velocity.width / 8
                    withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                        if showMenu {
                            let shouldClose = (overlayDragTranslation + velocityX) < -(sideMenuWidth * 0.4)
                            showMenu = !shouldClose
                        } else {
                            guard value.startLocation.x > 10 else {
                                overlayDragTranslation = 0
                                return
                            }
                            let shouldOpen = (overlayDragTranslation + velocityX) > (sideMenuWidth * 0.4)
                            showMenu = shouldOpen
                            if shouldOpen {
                                onSwipeLeft?()
                            }
                        }
                        overlayDragTranslation = 0
                    }
                }
            }
    }
    
    func showSideBar() {
        if movesContentWithMenu {
            applyOffset(sideMenuWidth)
            if !showMenu {
                showMenu = true
            }
        } else {
            withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                showMenu = true
                overlayDragTranslation = 0
            }
        }
    }
    
    func reset() {
        if movesContentWithMenu {
            applyOffset(0)
            if showMenu {
                showMenu = false
            }
        } else {
            withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                showMenu = false
                overlayDragTranslation = 0
            }
        }
    }

    func applyOffset(_ value: CGFloat) {
        offsetX = max(min(value, sideMenuWidth), 0)
        lastOffsetX = offsetX
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var showMenu = true
        
        var body: some View {
            AnimatedSideBar(
                rotatesWhenExpands: true,
                disableInteraction: true,
                sideMenuWidth: 250,
                cornerRadius: 25,
                onSwipeLeft: {
                    print("Swiped")
                },
                showMenu: $showMenu,
                content: { _ in
                    ZStack {
                        Color.white
                        Text("Main Content")
                            .font(.largeTitle)
                            .foregroundColor(.black)
                    }
                },
                menuView: { _ in
                    VStack {
                        Text("Menu Item 1")
                        Text("Menu Item 2")
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                },
                background: {
                    Color.clear
                }
            )
        }
    }
    
    return PreviewWrapper()
}
