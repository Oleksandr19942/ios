//
//  FileRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
//

import Foundation

protocol FileRepository {
    func fetchFiles(byUserId userId: String) async throws -> [FileDataModel]
    func fetchFiles(byChatId chatId: String) async throws -> [FileDataModel]
    func deleteFile(fileId: String) async throws
}
