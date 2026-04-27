//
//  ExpandableGlassMenu.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.04.2026.
//

import SwiftUI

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
            if isCollapsed {
                label
                    .frame(width: labelSize.width, height: labelSize.height)
            } else {
                ZStack(alignment: alignment) {
                    content
                        .opacity(contentOpacity)
                        .onGeometryChange(for: CGSize.self) { proxy in
                            proxy.size
                        } action: { newValue in
                            contentSize = newValue
                        }
                        .fixedSize()
                        .frame(width: resolvedWidth, height: resolvedHeight)

                    label
                        .opacity(1 - labelOpacity)
                        .frame(width: labelSize.width, height: labelSize.height)
                }
                .clipShape(.rect(cornerRadius: cornerRadius))
                .offset(y: offset * blurProgress)
            }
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
