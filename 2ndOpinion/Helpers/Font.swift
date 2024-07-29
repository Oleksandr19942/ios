//
//  Font.swift
//  2ndOpinion
//
//  Created by work on 01.07.2024.
//

import SwiftUI

extension Font {
    
    enum Fonts {
        case redditSans
    }
    
    static func getFont(_ fonts: Fonts) -> Font {
        switch fonts {
        case .redditSans: return .custom("Inter", size: 34)
        }
    }
}
