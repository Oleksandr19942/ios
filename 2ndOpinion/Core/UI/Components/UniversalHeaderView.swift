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
    var onLeftTap: (() -> Void)? = nil
    var onRightTap: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            if let leftImage = leftImage {
                if useCircleLeftButton {
                    Button(action: {
                        onLeftTap?()
                    }) {
                        Image(leftImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .frame(width: 44, height: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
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
                    Button(action: { onRightTap?() }) {
                        Image(rightImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundColor(isRightDisabled ? .gray : activeRightColor)
                            .frame(width: 44, height: 44, alignment: .trailing)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(isRightDisabled)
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
        .padding(.horizontal)
        .padding(.top, topPadding)
        .frame(height: 42)
    }
}
