//
//  Website.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.11.2025.
//

import Foundation

struct Website: Identifiable {
    let id = UUID()
    let title: String
    let url: String
    let imageURL: String
    var subtitle: String
}
