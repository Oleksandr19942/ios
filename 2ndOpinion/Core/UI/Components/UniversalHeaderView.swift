//
//  UniversalHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.11.2025.
//

import SwiftUI

struct UniversalHeaderView: View {
    var leftImage: String? = nil
    var rightText: String? = nil
    var rightImage: String? = nil
    var title: String? = nil

    var isRightDisabled: Bool = false
    var activeRightColor: Color = .blue43
    var topPadding: CGFloat = 0
    var useCircleLeftButton: Bool = false
    var usePlainRightButton: Bool = false
    var iconButtonBackgroundColor: Color? = nil
    var onLeftTap: (() -> Void)? = nil
    var onRightTap: (() -> Void)? = nil

    private var headerHeight: CGFloat {
        iconButtonBackgroundColor == nil ? 42 : 44
    }

    private var resolvedTopPadding: CGFloat {
        if topPadding > 0 {
            return topPadding
        }
        return iconButtonBackgroundColor == nil ? 0 : 16
    }

    var body: some View {
        HStack {
            if let leftImage = leftImage {
                if useCircleLeftButton {
                    headerIconButton(image: leftImage, action: { onLeftTap?() })
                } else {
                    UniversalCircleButton(action: {
                        onLeftTap?()
                    }) {
                        Image(leftImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundColor(.blue43)
                    }
                }
            }
            
            Spacer()
            
            if let rightText = rightText {
                UniversalWidthCircleButton(action: { onRightTap?() }) {
                    Text(rightText)
                        .customFont(style: .bodyLSemiCustom)
                        .foregroundColor(isRightDisabled ? .gray : activeRightColor)
                }
                .disabled(isRightDisabled)
            } else if let rightImage = rightImage {
                if usePlainRightButton {
                    headerIconButton(
                        image: rightImage,
                        action: { onRightTap?() },
                        isDisabled: isRightDisabled,
                        foregroundColor: isRightDisabled ? .gray : activeRightColor
                    )
                } else {
                    UniversalCircleButton(action: { onRightTap?() }) {
                        Image(rightImage)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(isRightDisabled ? .gray : activeRightColor)
                    }
                    .disabled(isRightDisabled)
                }
            }
        }
        .overlay {
            if let title = title {
                Text(title)
                    .customFont(style: .bodyLSemiCustom)
                    .foregroundColor(.primary)
            }
        }
        .frame(height: headerHeight)
        .padding(.top, resolvedTopPadding)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func headerIconButton(
        image: String,
        action: @escaping () -> Void,
        isDisabled: Bool = false,
        foregroundColor: Color? = nil
    ) -> some View {
        Button(action: action) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundColor(foregroundColor)
                .padding(iconButtonBackgroundColor == nil ? 0 : 10)
                .background {
                    if let iconButtonBackgroundColor {
                        Circle().fill(iconButtonBackgroundColor)
                    }
                }
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}
