//
//  UniversalWidthCircleButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.04.2026.
//


import SwiftUI

struct UniversalWidthCircleButton<Content: View>: View {
    let action: () -> Void
    let backgroundColor: Color?
    let content: () -> Content

    init(
        action: @escaping () -> Void,
        backgroundColor: Color? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.action = action
        self.backgroundColor = backgroundColor
        self.content = content
    }
    
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            Button(action: action) {
                Group {
                    if let backgroundColor {
                        content()
                            .padding(.horizontal, 16)
                            .frame(height: 32)
                            .background(shape.fill(backgroundColor))
                    } else {
                        content()
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                    }
                }
                .contentShape(shape)
            }
            .buttonStyle(
                InteractiveGlassStyle(
                    shape: shape,
                    tintOpacity: 1,
                    scale: 1.08,
                    width: nil,
                    height: nil
                )
            )
            .frame(height: backgroundColor == nil ? 44 : 32)
            .clipShape(shape)
            .contentShape(shape)
            .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
        } else {
            Button(action: action) {
                Group {
                    if let backgroundColor {
                        content()
                            .padding(.horizontal, 8)
                            .frame(height: 32)
                            .background(shape.fill(backgroundColor))
                    } else {
                        content()
                            .padding(.horizontal, 12)
                            .frame(height: 44)
                    }
                }
                .contentShape(shape)
            }
            .buttonStyle(.plain)
            .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
        }
    }
}

#Preview("UniversalWidthCircleButton") {
    VStack(spacing: 12) {
        UniversalWidthCircleButton(action: {}) {
            Text("Cancel")
                .foregroundColor(.blue)
                .font(.system(size: 17, weight: .semibold))
        }

        UniversalWidthCircleButton(action: {}, backgroundColor: Color.black.opacity(0.06)) {
            Text("Done")
                .foregroundColor(.primary)
                .font(.system(size: 15, weight: .medium))
                .padding(.horizontal, 8)
        }
    }
    .padding()
    .background(Color(.systemBackground))
}
