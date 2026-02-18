//
//  Route.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 04.01.2025.
//

import SwiftUI

enum Route: Hashable, Codable {
    case chat
    case profile
    case savedMessages
    case medicalRecords
    case sources
    case soapNotes
    case soapNoteDetails(id: String, openInEditMode: Bool)
    case library
    case health
}
