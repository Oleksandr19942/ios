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
    var fetchFilesCallCount = 0
    var fetchFilesArguments: [String] = []
    var deleteFileCallCount = 0
    var deleteFileArguments: [String] = []
    
    // MARK: - FileRepository Protocol
    
    func fetchFiles(byUserId userId: String) async throws -> [FileDataModel] {
        fetchFilesCallCount += 1
        fetchFilesArguments.append(userId)
        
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
        fetchFilesCallCount = 0
        fetchFilesArguments = []
        deleteFileCallCount = 0
        deleteFileArguments = []
    }
    
    func addFile(_ file: FileDataModel) {
        files.append(file)
    }
}
