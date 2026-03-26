//
//  FileNetworkService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
//

import Foundation

protocol FileNetworkService {
    func fetchFiles(byUserId userId: String) async throws -> [DataFromFile]
    func fetchFiles(byChatId chatId: String) async throws -> [DataFromFile]
    func deleteFile(fileId: String) async throws
}
