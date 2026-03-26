//
//  MockFileRepository.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import Foundation
@testable import _ndOpinion

final class MockFileRepository: FileRepository {
    
    // MARK: - Test Data
    var files: [FileDataModel] = []
    
    // MARK: - Error Simulation
    var shouldThrowError: Bool = false
    var errorToThrow: Error = NSError(domain: "MockFileRepository", code: -1, userInfo: nil)
    
    // MARK: - Call Tracking
    var fetchFilesByUserCallCount = 0
    var fetchFilesByUserArguments: [String] = []
    var fetchFilesByChatCallCount = 0
    var fetchFilesByChatArguments: [String] = []
    var deleteFileCallCount = 0
    var deleteFileArguments: [String] = []
    
    // MARK: - FileRepository Protocol
    
    func fetchFiles(byUserId userId: String) async throws -> [FileDataModel] {
        fetchFilesByUserCallCount += 1
        fetchFilesByUserArguments.append(userId)
        
        if shouldThrowError {
            throw errorToThrow
        }

        return files
    }

    func fetchFiles(byChatId chatId: String) async throws -> [FileDataModel] {
        fetchFilesByChatCallCount += 1
        fetchFilesByChatArguments.append(chatId)
        
        if shouldThrowError {
            throw errorToThrow
        }

        return files
    }
    
    func deleteFile(fileId: String) async throws {
        deleteFileCallCount += 1
        deleteFileArguments.append(fileId)
        
        if shouldThrowError {
            throw errorToThrow
        }
        
        files.removeAll { $0.id == fileId }
    }
    
    // MARK: - Test Helpers
    
    func reset() {
        files = []
        shouldThrowError = false
        fetchFilesByUserCallCount = 0
        fetchFilesByUserArguments = []
        fetchFilesByChatCallCount = 0
        fetchFilesByChatArguments = []
        deleteFileCallCount = 0
        deleteFileArguments = []
    }
    
    func addFile(_ file: FileDataModel) {
        files.append(file)
    }
}
