//
//  Extension+UIApplication.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.11.2025.
//

import SwiftUI

extension UIApplication {
    static var topSafeAreaInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows
            .first?.safeAreaInsets.top ?? 0
    }
}
