//
//  MediaItem.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.01.2026.
//

import SwiftUI

enum MediaItem: Hashable {
    case image(UIImage, URL)
    case file(URL)
    case medicalRecord(MedicalRecord)
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .image(_, let url):
            hasher.combine(url)
        case .file(let url):
            hasher.combine(url)
        case .medicalRecord(let record):
            hasher.combine(record.id)
        }
    }
    
    static func ==(lhs: MediaItem, rhs: MediaItem) -> Bool {
        switch (lhs, rhs) {
        case (.image(_, let lhsURL), .image(_, let rhsURL)):
            return lhsURL == rhsURL
        case (.file(let lhsURL), .file(let rhsURL)):
            return lhsURL == rhsURL
        case (.medicalRecord(let lhsRecord), .medicalRecord(let rhsRecord)):
            return lhsRecord.id == rhsRecord.id
        default:
            return false
        }
    }
}
