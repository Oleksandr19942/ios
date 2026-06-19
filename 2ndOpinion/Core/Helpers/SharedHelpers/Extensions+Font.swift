//
//  Extensions+Font.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.03.2025.
//

import SwiftUI

extension Font {
    // Headlines
    static let h1Semi = Font.system(size: 32, weight: .semibold, design: .default)
    static let h1Bold = Font.system(size: 32, weight: .bold, design: .default)
    static let h2Semi = Font.system(size: 28, weight: .semibold, design: .default)
    static let h2Bold = Font.system(size: 28, weight: .bold, design: .default)
    static let h3Semi = Font.system(size: 24, weight: .semibold, design: .default)
    static let h3Bold = Font.system(size: 24, weight: .bold, design: .default)
    static let h4Semi = Font.system(size: 20, weight: .semibold, design: .default)
    static let h4Bold = Font.system(size: 20, weight: .bold, design: .default)
    static let h5Semi = Font.system(size: 18, weight: .semibold, design: .default)
    static let h5Bold = Font.system(size: 16, weight: .bold, design: .default)
    
    // Body
    static let bodyLRegular = Font.system(size: 16, weight: .regular, design: .default)
    static let bodyLMedium = Font.system(size: 16, weight: .medium, design: .default)
    static let bodyMRegular = Font.system(size: 14, weight: .regular, design: .default)
    static let bodyMMedium = Font.system(size: 14, weight: .medium, design: .default)
    static let bodySRegular = Font.system(size: 12, weight: .regular, design: .default)
    static let bodySMedium = Font.system(size: 12, weight: .medium, design: .default)
    static let bodyXSMedium = Font.system(size: 10, weight: .medium, design: .default)
    static let bodyXSRegular = Font.system(size: 10, weight: .regular, design: .default)
    
    // Buttons
    static let buttonL = Font.system(size: 16, weight: .medium, design: .default)
    static let buttonM = Font.system(size: 14, weight: .medium, design: .default)
}

struct TypographyStyle: Equatable {
    let font: Font
    let fontSize: CGFloat
    let lineHeight: CGFloat
    let letterSpacing: CGFloat
    
    var cacheKey: String {
        "\(fontSize)-\(lineHeight)-\(letterSpacing)"
    }
}
extension TypographyStyle {
    // Headlines
    static let h1Semi = TypographyStyle(font: .h1Semi, fontSize: 32, lineHeight: 40, letterSpacing: 0.5)
    static let h1Bold = TypographyStyle(font: .h1Bold, fontSize: 32, lineHeight: 40, letterSpacing: 0.5)
    static let h2Semi = TypographyStyle(font: .h2Semi, fontSize: 28, lineHeight: 36, letterSpacing: 0.5)
    static let h2Bold = TypographyStyle(font: .h2Bold, fontSize: 28, lineHeight: 36, letterSpacing: 0.5)
    static let h2BoldCenter = TypographyStyle(font: .system(size: 28, weight: .bold, design: .default), fontSize: 28,lineHeight: 34, letterSpacing: 0.38)

    static let h3Semi = TypographyStyle(font: .h3Semi, fontSize: 24, lineHeight: 32, letterSpacing: 0.5)
    static let h3Bold = TypographyStyle(font: .h3Bold, fontSize: 24, lineHeight: 32, letterSpacing: 0.5)
    static let h4Semi = TypographyStyle(font: .h4Semi, fontSize: 20, lineHeight: 28, letterSpacing: 0)
    static let h4Bold = TypographyStyle(font: .h4Bold, fontSize: 20, lineHeight: 28, letterSpacing: 0)
    static let h5Semi = TypographyStyle(font: .h5Semi, fontSize: 18, lineHeight: 24, letterSpacing: 0)
    static let h5Bold = TypographyStyle(font: .h5Bold, fontSize: 16, lineHeight: 24, letterSpacing: 0)
    
    // Body
    static let bodyLRegular = TypographyStyle(font: .bodyLRegular, fontSize: 16, lineHeight: 22, letterSpacing: 0)
    static let bodyLMedium = TypographyStyle(font: .bodyLMedium, fontSize: 16, lineHeight: 22, letterSpacing: 0)
    static let bodyMRegular = TypographyStyle(font: .bodyMRegular, fontSize: 14, lineHeight: 20, letterSpacing: 0)
    static let bodyMRegularLH = TypographyStyle(font: .bodyMRegular, fontSize: 14, lineHeight: 16, letterSpacing: 0)
    static let bodyMMedium = TypographyStyle(font: .bodyMMedium, fontSize: 14, lineHeight: 20, letterSpacing: 0)
    static let bodySRegular = TypographyStyle(font: .bodySRegular, fontSize: 12, lineHeight: 16, letterSpacing: 0)
    static let bodySMedium = TypographyStyle(font: .bodySMedium, fontSize: 12, lineHeight: 16, letterSpacing: 0)
    static let bodyXSMedium = TypographyStyle(font: .bodyXSMedium, fontSize: 10, lineHeight: 12, letterSpacing: 0)
    static let bodyXSRegular = TypographyStyle(font: .bodyXSRegular, fontSize: 10, lineHeight: 12, letterSpacing: 0)
    static let bodyLSemibold = TypographyStyle(font: .system(size: 16, weight: .semibold, design: .default),fontSize: 16, lineHeight: 24, letterSpacing: 0)
    static let h1Regular = TypographyStyle(font: .system(size: 32, weight: .regular, design: .default),fontSize: 32,lineHeight: 40, letterSpacing: 0)
    static let bodyXLRegular = TypographyStyle(font: .system(size: 18, weight: .regular, design: .default),fontSize: 18,lineHeight: 24, letterSpacing: 0)
    static let bodyLMediumTight = TypographyStyle(font: .system(size: 16, weight: .medium, design: .default),fontSize: 16,lineHeight: 20,
        letterSpacing: -0.41)
    static let bodyLExact = TypographyStyle(font: .system(size: 16, weight: .semibold, design: .default), fontSize: 16, lineHeight: 20,letterSpacing: 0)
    static let bodyLSemiCustom = TypographyStyle(font: .system(size: 16, weight: .semibold), fontSize: 16, lineHeight: 20, letterSpacing: 0)
    static let bodyLRegular16_20 = TypographyStyle(
        font: .system(size: 16, weight: .regular, design: .default),
        fontSize: 16,
        lineHeight: 20,
        letterSpacing: 0
    )
    static let conditionDetailBody = TypographyStyle(
        font: .system(size: 17, weight: .regular, design: .default),
        fontSize: 17,
        lineHeight: 24,
        letterSpacing: 0
    )
    static let conditionDetailSecondary = TypographyStyle(
        font: .system(size: 16, weight: .regular, design: .default),
        fontSize: 16,
        lineHeight: 20,
        letterSpacing: 0
    )

    // Buttons
    static let buttonL = TypographyStyle(font: .buttonL, fontSize: 16, lineHeight: 20, letterSpacing: -0.5)
    static let buttonM = TypographyStyle(font: .buttonM, fontSize: 14, lineHeight: 20, letterSpacing: -0.25)
}

extension View {
    func customFont(style: TypographyStyle) -> some View {
        self
            .font(style.font)
            .tracking(style.letterSpacing)
            .lineSpacing(style.lineHeight - style.fontSize)
    }
}

