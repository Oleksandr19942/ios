//
//  FileItem.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.09.2025.
//

import SwiftUI

enum FileItem: Hashable {
    case image(file: CustomDataFilesType, url: String)
    case pdf(file: CustomDataFilesType)
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .image(let file, let url):
            hasher.combine("image")
            hasher.combine(url)
            hasher.combine(file.link)
        case .pdf(let file):
            hasher.combine("pdf")
            hasher.combine(file.link)
            hasher.combine(file.avatar)
        }
    }
    
    static func ==(lhs: FileItem, rhs: FileItem) -> Bool {
        switch (lhs, rhs) {
        case (.image(_, let lhsURL), .image(_, let rhsURL)):
            return lhsURL == rhsURL
        case (.pdf(let lhsFile), .pdf(let rhsFile)):
            return lhsFile.link == rhsFile.link && lhsFile.avatar == rhsFile.avatar
        default:
            return false
        }
    }
}
