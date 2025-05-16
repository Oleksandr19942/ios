//
//  DraggableOverlay.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 04.02.2025.
//

import SwiftUI

struct DraggableOverlay<Content: View>: View {
    @Binding var isOpen: Bool
    var openSideBar: (() -> Void)?
    @State private var dragOffset: CGFloat = 0
    
    @ViewBuilder var content: () -> Content
    
    var body: some View {
        if isOpen {
            content()
                .zIndex(1)
                .offset(x: dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if value.translation.width > 0 {
                                dragOffset = value.translation.width
                            }
                        }
                        .onEnded { value in
                            if value.translation.width > 100 {
                                isOpen = false
                                openSideBar?() 
                            }
                            withAnimation {
                                dragOffset = 0
                            }
                        }
                )
                .transition(.move(edge: .trailing))
        }
    }
}
