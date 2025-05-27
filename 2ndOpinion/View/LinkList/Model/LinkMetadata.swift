//
//  LinkMetadata.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import Foundation

struct LinkMetadata: Identifiable {
    let id = UUID()
    let url: String
    var title: String
    var description: String
    var imageUrl: String?
}
