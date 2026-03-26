//
//  FileListViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
@testable import _ndOpinion

@MainActor
final class FileListViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: FileListViewModel!
    private var mockFileRepository: MockFileRepository!
    private var modelContainer: ModelContainer!
    private var modelContext: ModelContext!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        mockFileRepository = MockFileRepository()
        modelContainer = createInMemoryModelContainer()
        modelContext = modelContainer.mainContext
        sut = FileListViewModel(
            fileRepository: mockFileRepository,
            modelContext: modelContext
        )
    }
    
    override func tearDown() async throws {
        sut = nil
        mockFileRepository = nil
        modelContext = nil
        modelContainer = nil
        try await super.tearDown()
    }
    
    // MARK: - Helper Methods
    
    private func createTestFile(
        id: String = UUID().uuidString,
        name: String = "test-file.pdf",
        path: String? = nil,
        chatId: String = "chat-id",
        createdAt: Date? = nil
    ) -> FileDataModel {
        return FileDataModel(
            id: id,
            name: name,
            path: path,
            createdAt: createdAt,
            chatId: chatId
        )
    }
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        XCTAssertTrue(sut.files.isEmpty)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }
    
    // MARK: - fetchFiles Tests
    
    func testFetchFiles_Success_UpdatesFiles() async {
        // Given
        let file1 = createTestFile(id: "file-1", name: "document.pdf")
        let file2 = createTestFile(id: "file-2", name: "image.png")
        mockFileRepository.files = [file1, file2]
        
        // When
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // Then
        XCTAssertEqual(mockFileRepository.fetchFilesByUserCallCount, 1)
        XCTAssertEqual(mockFileRepository.fetchFilesByUserArguments.first, "test-user-id")
        XCTAssertEqual(sut.files.count, 2)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }

    func testFetchFilesByChatId_Success_UpdatesFiles() async {
        let file1 = createTestFile(id: "file-1", name: "document.pdf", chatId: "chat-42")
        let file2 = createTestFile(id: "file-2", name: "image.png", chatId: "chat-42")
        mockFileRepository.files = [file1, file2]

        await sut.fetchFiles(byChatId: "chat-42")

        XCTAssertEqual(mockFileRepository.fetchFilesByChatCallCount, 1)
        XCTAssertEqual(mockFileRepository.fetchFilesByChatArguments.first, "chat-42")
        XCTAssertEqual(sut.files.count, 2)
        XCTAssertNil(sut.errorMessage)
    }
    
    func testFetchFiles_SortsByNewestDateFirst() async {
        // Given
        let oldest = Date(timeIntervalSince1970: 1_700_000_000)
        let middle = Date(timeIntervalSince1970: 1_710_000_000)
        let newest = Date(timeIntervalSince1970: 1_720_000_000)
        let file1 = createTestFile(id: "file-1", name: "first.pdf", createdAt: oldest)
        let file2 = createTestFile(id: "file-2", name: "second.pdf", createdAt: newest)
        let file3 = createTestFile(id: "file-3", name: "third.pdf", createdAt: middle)
        mockFileRepository.files = [file1, file2, file3]
        
        // When
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // Then - newest first
        XCTAssertEqual(sut.files.first?.id, "file-2")
        XCTAssertEqual(sut.files.last?.id, "file-1")
    }
    
    func testFetchFiles_EmptyResult() async {
        // Given
        mockFileRepository.files = []
        
        // When
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // Then
        XCTAssertTrue(sut.files.isEmpty)
        XCTAssertNil(sut.errorMessage)
    }
    
    func testFetchFiles_Error_SetsErrorMessage() async {
        // Given
        mockFileRepository.shouldThrowError = true
        mockFileRepository.errorToThrow = NSError(
            domain: "TestError",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "Network error"]
        )
        
        // When
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // Then
        XCTAssertTrue(sut.files.isEmpty)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.errorMessage?.contains("Failed to fetch files") ?? false)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testFetchFiles_SetsIsLoadingDuringOperation() async {
        // Given
        mockFileRepository.files = []
        
        // Before
        XCTAssertFalse(sut.isLoading)
        
        // When
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // After - should be reset
        XCTAssertFalse(sut.isLoading)
    }
    
    func testFetchFiles_ClearsErrorMessageOnStart() async {
        // Given
        sut.errorMessage = "Previous error"
        mockFileRepository.files = []
        
        // When
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // Then
        XCTAssertNil(sut.errorMessage)
    }
    
    // MARK: - deleteFile Tests
    
    func testDeleteFile_Success_RemovesFile() async {
        // Given
        let file1 = createTestFile(id: "file-1", name: "document.pdf")
        let file2 = createTestFile(id: "file-2", name: "image.png")
        mockFileRepository.files = [file1, file2]
        await sut.fetchFiles(byUserId: "test-user-id")
        XCTAssertEqual(sut.files.count, 2)
        
        // When
        await sut.deleteFile(fileId: "file-1")
        
        // Then
        XCTAssertEqual(mockFileRepository.deleteFileCallCount, 1)
        XCTAssertEqual(mockFileRepository.deleteFileArguments.first, "file-1")
        XCTAssertEqual(sut.files.count, 1)
        XCTAssertFalse(sut.files.contains(where: { $0.id == "file-1" }))
        XCTAssertTrue(sut.files.contains(where: { $0.id == "file-2" }))
    }
    
    func testDeleteFile_NonExistentFile_DoesNothing() async {
        // Given
        let file1 = createTestFile(id: "file-1")
        mockFileRepository.files = [file1]
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // When
        await sut.deleteFile(fileId: "non-existent-file")
        
        // Then
        XCTAssertEqual(mockFileRepository.deleteFileCallCount, 1)
        XCTAssertEqual(sut.files.count, 1) // File count unchanged
    }
    
    func testDeleteFile_Error_SetsErrorMessage() async {
        // Given
        let file1 = createTestFile(id: "file-1")
        mockFileRepository.files = [file1]
        await sut.fetchFiles(byUserId: "test-user-id")
        mockFileRepository.shouldThrowError = true
        mockFileRepository.errorToThrow = NSError(
            domain: "TestError",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "Delete failed"]
        )
        
        // When
        await sut.deleteFile(fileId: "file-1")
        
        // Then
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.errorMessage?.contains("Failed to delete file") ?? false)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testDeleteFile_SetsIsLoadingDuringOperation() async {
        // Given
        let file1 = createTestFile(id: "file-1")
        mockFileRepository.files = [file1]
        await sut.fetchFiles(byUserId: "test-user-id")
        
        // Before
        XCTAssertFalse(sut.isLoading)
        
        // When
        await sut.deleteFile(fileId: "file-1")
        
        // After - should be reset
        XCTAssertFalse(sut.isLoading)
    }
    
    func testDeleteFile_ClearsErrorMessageOnStart() async {
        // Given
        let file1 = createTestFile(id: "file-1")
        mockFileRepository.files = [file1]
        await sut.fetchFiles(byUserId: "test-user-id")
        sut.errorMessage = "Previous error"
        
        // When
        await sut.deleteFile(fileId: "file-1")
        
        // Then
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - appendUploadedFiles Tests

    func testAppendUploadedFiles_InsertsPlaceholderIntoListAndStore() throws {
        let url = "https://example.com/report.pdf"

        sut.appendUploadedFiles(
            urls: [url],
            userId: "user-1",
            chatId: "chat-1"
        )

        XCTAssertEqual(sut.files.count, 1)
        XCTAssertEqual(sut.files.first?.path, url)

        let descriptor = FetchDescriptor<FileDataModel>(
            predicate: #Predicate { $0.path == url }
        )
        let storedFiles = try modelContext.fetch(descriptor)
        XCTAssertEqual(storedFiles.count, 1)
        XCTAssertEqual(storedFiles.first?.path, url)
    }

    func testAppendUploadedFiles_SkipsDuplicateWhenAlreadyPersistedButNotLoadedInMemory() throws {
        let url = "https://example.com/existing.pdf"
        let persistedFile = createTestFile(
            id: "persisted-file",
            name: "existing.pdf",
            path: url,
            chatId: "chat-1"
        )
        modelContext.insert(persistedFile)
        try modelContext.save()
        sut.files = []

        sut.appendUploadedFiles(
            urls: [url],
            userId: "user-1",
            chatId: "chat-1"
        )

        let descriptor = FetchDescriptor<FileDataModel>(
            predicate: #Predicate { $0.path == url }
        )
        let storedFiles = try modelContext.fetch(descriptor)
        XCTAssertEqual(storedFiles.count, 1)
        XCTAssertTrue(sut.files.isEmpty)
    }
    
    // MARK: - Multiple Operations Tests
    
    func testMultipleFetchCalls_UpdatesFiles() async {
        // Given - first fetch
        let file1 = createTestFile(id: "file-1")
        mockFileRepository.files = [file1]
        await sut.fetchFiles(byUserId: "user-1")
        XCTAssertEqual(sut.files.count, 1)
        
        // When - second fetch with different data
        let file2 = createTestFile(id: "file-2")
        let file3 = createTestFile(id: "file-3")
        mockFileRepository.files = [file2, file3]
        await sut.fetchFiles(byUserId: "user-1")
        
        // Then - should have new files
        XCTAssertEqual(sut.files.count, 2)
        XCTAssertEqual(mockFileRepository.fetchFilesByUserCallCount, 2)
    }

    func testFetchFiles_SameScopeWithoutForceRefresh_SkipsSecondRequest() async {
        let file1 = createTestFile(id: "file-1")
        mockFileRepository.files = [file1]

        await sut.fetchFiles(byUserId: "user-1", forceRefresh: false)

        let file2 = createTestFile(id: "file-2")
        mockFileRepository.files = [file2]
        await sut.fetchFiles(byUserId: "user-1", forceRefresh: false)

        XCTAssertEqual(mockFileRepository.fetchFilesByUserCallCount, 1)
        XCTAssertEqual(sut.files.count, 1)
        XCTAssertEqual(sut.files.first?.id, "file-1")
    }
    
    func testDeleteAllFiles_EmptiesFilesList() async {
        // Given
        let file1 = createTestFile(id: "file-1")
        let file2 = createTestFile(id: "file-2")
        mockFileRepository.files = [file1, file2]
        await sut.fetchFiles(byUserId: "test-user-id")
        XCTAssertEqual(sut.files.count, 2)
        
        // When
        await sut.deleteFile(fileId: "file-1")
        await sut.deleteFile(fileId: "file-2")
        
        // Then
        XCTAssertTrue(sut.files.isEmpty)
        XCTAssertEqual(mockFileRepository.deleteFileCallCount, 2)
    }
}
