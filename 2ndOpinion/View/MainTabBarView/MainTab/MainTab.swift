//
//  MainTab.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.03.2026.
//


import SwiftUI

enum MainTab: CaseIterable {
    case profile
    case records
    case summaries
    
    var title: String {
        switch self {
        case .profile: "Profile".localized
        case .records: "Records".localized
        case .summaries: "Summaries".localized
        }
    }
    
    var icon: ImageResource {
        switch self {
        case .profile: .tabProfile
        case .records: .tabRecord
        case .summaries: .tabSummary
        }
    }
    
    var accentColor: Color {
        switch self {
        case .profile:
            return .blue43
        case .records:
            return .blue43
        case .summaries:
            return .blue43
        }
    }
}
