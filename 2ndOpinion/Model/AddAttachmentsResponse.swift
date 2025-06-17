//
//  AddAttachmentsResponse.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.06.2025.
//

import Foundation

struct AddAttachmentsResponse: Decodable {
    let id: String?
    let attachments: [customFilesType?]?
}
