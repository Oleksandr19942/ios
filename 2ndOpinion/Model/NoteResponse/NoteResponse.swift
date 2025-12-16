//
//  NoteResponse.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.12.2025.
//

import Foundation
import Amplify

struct NoteResponse: Decodable {
    var id: String?
    var userId: String?
    var content: String?
    var files: [customFilesType]?
    var createdAt: Temporal.DateTime?
    var updatedAt: Temporal.DateTime?
    var owner: String?
}
