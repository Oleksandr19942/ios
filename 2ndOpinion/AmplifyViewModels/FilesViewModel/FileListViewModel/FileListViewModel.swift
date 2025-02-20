//
//  FileListViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.02.2025.
//

import Amplify
import Foundation

class FileListViewModel: ObservableObject {
    @Published var files: [DataFromFile] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    func fetchFiles(byChatId chatId: String, query: String? = nil, pageSize: Int? = nil, pageNumber: Int? = nil) async {
        print("Fetching files for chatId: \(chatId)")
        await MainActor.run {
            self.isLoading = true
            self.errorMessage = nil
        }

        let customQuery = """
        query SearchFiles($chatId: String!, $query: String, $pageSize: Int, $pageNumber: Int) {
            searchFiles(chatId: $chatId, query: $query, pageSize: $pageSize, pageNumber: $pageNumber) {
                id
                name
                structuredInformation
                description
                type
                path
                owner
                createdAt
                updatedAt
                chatId
                messageId
                isDeleted
            }
        }
        """

        var variables: [String: Any] = ["chatId": chatId]
        if let query = query { variables["query"] = query }
        if let pageSize = pageSize { variables["pageSize"] = pageSize }
        if let pageNumber = pageNumber { variables["pageNumber"] = pageNumber }

        let request = GraphQLRequest<SearchFilesResponse>(
            document: customQuery,
            variables: variables,
            responseType: SearchFilesResponse.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            print("Raw result: \(String(describing: result))")
            switch result {
            case .success(let response):
                await MainActor.run {
                    self.files = response.searchFiles
                    self.isLoading = false
                    print("Fetched files: \(response.searchFiles.count)")
                }
            case .failure(let apiError):
                await MainActor.run {
                    self.isLoading = false
                    self.errorMessage = "Failed to fetch files: \(apiError.localizedDescription)"
                    print("Failed to fetch files: \(apiError.localizedDescription)")
                    print("Full error: \(apiError)")
                    if let underlyingError = apiError.underlyingError {
                        print("Underlying error: \(underlyingError)")
                    }
                }
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Unexpected error: \(error.localizedDescription)"
                print("Unexpected error: \(error)")
            }
        }
    }
}

struct SearchFilesResponse: Codable {
    let searchFiles: [DataFromFile]
}
