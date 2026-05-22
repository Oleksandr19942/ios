//
//  AttachmentType.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import Foundation

enum AttachmentType: String, CaseIterable, Identifiable {
    case media = "Media"
    case files = "Files"
    case audioRecords = "Audio records"
    case noAttachments = "No attachments"
    
    var id: String { self.rawValue }
    
    var localized: String {
        self.rawValue.localized
    }
}
