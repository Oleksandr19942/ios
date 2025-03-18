//
//  NormalizeFileName.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.03.2025.
//

import Foundation

func normalizeFileName(_ fileName: String) -> String {
    let fileExtension = (fileName as NSString).pathExtension
    let baseName = fileName.replacingOccurrences(of: ".\(fileExtension)", with: "")
    let decomposedString = baseName.decomposedStringWithCompatibilityMapping
    let asciiEncoded = decomposedString.filter { $0.isASCII }
    let normalized = asciiEncoded.replacingOccurrences(of: "\\s+", with: "_", options: .regularExpression)
    let allowedCharacters = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
    let cleanedBaseName = normalized.components(separatedBy: allowedCharacters.inverted).joined()
    return cleanedBaseName + (fileExtension.isEmpty ? "" : ".\(fileExtension)")
}
