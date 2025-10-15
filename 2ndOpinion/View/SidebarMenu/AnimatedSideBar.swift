//
//  AnimatedSideBar.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 02.06.2024.
//

import SwiftUI

struct AnimatedSideBar<Content: View, MenuView: View, Background: View>: View {
    var rotatesWhenExpands: Bool = true
    var disableInteraction: Bool = true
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
    @State private var progress: CGFloat = 0
    
    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let safeArea = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
                .keyWindow?.safeAreaInsets ?? .zero
            
            ZStack(alignment: .leading) {
                menuView(safeArea)
                    .frame(width: sideMenuWidth)
                    .offset(x: showMenu ? 0 : -sideMenuWidth * (1 - progress))
                    .zIndex(0)
                
                content(safeArea)
                    .frame(width: size.width)
                    .overlay {
                        if disableInteraction && progress > 0 {
                            Rectangle()
                                .fill(.black.opacity(progress * 0.5))
                                .onTapGesture {
                                    withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                                        reset()
                                    }
                                }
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
            .frame(width: size.width, height: size.height)
            .contentShape(.rect)
            .gesture(dragGesture)
            .onChange(of: showMenu, initial: true) { _, newValue in
                withAnimation(.easeInOut(duration: 0.3)) {
                    if newValue {
                        showSideBar()
                    } else {
                        reset()
                    }
                }
            }
            .onChange(of: sideMenuWidth) { newWidth in
                withAnimation(.easeInOut(duration: 0.32)) {
                    if showMenu {
                        offsetX = newWidth
                        lastOffsetX = offsetX
                    } else {
                        offsetX = min(offsetX, newWidth)
                        lastOffsetX = min(lastOffsetX, newWidth)
                    }
                    calculateProgress()
                }
            }
            .onAppear {
                calculateProgress()
            }
        }
        .background(background)
        .ignoresSafeArea()
    }
    
    var dragGesture: some Gesture {
        DragGesture()
            .updating($isDragging) { _, out, _ in
                out = true
            }
            .onChanged { value in
                guard value.startLocation.x > 10 else { return }
                
                let translationX = isDragging ? max(min(value.translation.width + lastOffsetX, sideMenuWidth), 0) : 0
                offsetX = translationX
                calculateProgress()
            }
            .onEnded { value in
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
            }
    }
    
    func showSideBar() {
        offsetX = sideMenuWidth
        lastOffsetX = offsetX
        showMenu = true
        calculateProgress()
    }
    
    func reset() {
        offsetX = 0
        lastOffsetX = 0
        showMenu = false
        calculateProgress()
    }
    
    func calculateProgress() {
        progress = max(min(offsetX / max(sideMenuWidth, 1), 1), 0)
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
