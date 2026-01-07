//
//  Extension+AnyTransition .swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.01.2026.
//

import SwiftUI

extension AnyTransition {
    static var pushFromRight: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing),
            removal: .move(edge: .leading)
        )
    }
}
