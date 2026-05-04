//
//  TempAttachment.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.08.2025.
//

import SwiftUI

enum TempAttachment: Identifiable, Equatable {
    case image(UIImage, URL)
    case document(URL)

    var id: String {
        switch self {
        case .image(_, let url):
            return url.absoluteString
        case .document(let url):
            return url.absoluteString
        }
    }
}
