//
//  FileObject.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2025.
//

import Foundation

public struct FileObject: Decodable {
    let link: String?
    let name: String?
    let thumbnail: String?
    let avatar: String?
    let type: String?
}
