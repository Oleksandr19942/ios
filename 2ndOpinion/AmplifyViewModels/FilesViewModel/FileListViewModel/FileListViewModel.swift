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
    
    func fetchFiles(byChatId chatId: String, query: String? = nil, limit: Int? = nil) async {
        print("Fetching files for chatId: \(chatId)")

        await MainActor.run {
            self.isLoading = true
            self.errorMessage = nil
        }

        let customQuery = """
        query SearchFiles($chatId: String!, $query: String, $limit: Int) {
            searchFiles(chatId: $chatId, query: $query, limit: $limit) {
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
        if let limit = limit { variables["limit"] = limit }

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
                    print("Files before filtering: \(response.searchFiles.count)")
                    for file in response.searchFiles {
                        print("File ID: \(file.id), isDeleted: \(String(describing: file.isDeleted))")
                    }
                    
                    self.files = response.searchFiles.filter { $0.isDeleted != true }
                    
                    print("Files after filtering: \(self.files.count)")
                    for file in self.files {
                        print("Filtered File ID: \(file.id), isDeleted: \(String(describing: file.isDeleted))")
                    }
                    
                    self.isLoading = false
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
    
    func deleteFile(fileId: String) async {
        await MainActor.run {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        let mutation = """
            mutation DeleteFile($id: String!) {
                deleteFile(id: $id)
            }
            """
        
        let variables: [String: Any] = ["id": fileId]
        
        let request = GraphQLRequest<String>(
            document: mutation,
            variables: variables,
            responseType: String.self
        )
        
        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                await MainActor.run {
                    if let index = self.files.firstIndex(where: { $0.id == fileId }) {
                        self.files.remove(at: index)
                    }
                    self.isLoading = false
                    print("Successfully deleted file with id: \(fileId)")
                }
            case .failure(let apiError):
                await MainActor.run {
                    self.isLoading = false
                    self.errorMessage = "Failed to delete file: \(apiError.localizedDescription)"
                    print("Failed to delete file: \(apiError.localizedDescription)")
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


//func fetchFiles(byChatId chatId: String, query: String? = nil, limit: Int = 2) async {
//    isLoading = true
//    errorMessage = nil
//
//    do {
//        let operationName = "searchFiles"
//        let queryArgument = query != nil ? ", query: \"\(query!)\"" : ""
//        let document = """
//        query SearchFiles {
//            \(operationName)(chatId: "\(chatId)", limit: \(limit)\(queryArgument)) {
//                id
//                name
//                structuredInformation
//                description
//                type
//                path
//                owner
//                createdAt
//                updatedAt
//                chatId
//                messageId
//                isDeleted
//            }
//        }
//        """
//
//        struct GraphQLResponse: Codable {
//            let searchFiles: [DataFromFile]
//        }
//
//        let request = GraphQLRequest<GraphQLResponse>(
//            document: document,
//            responseType: GraphQLResponse.self
//        )
//
//        print("Executing query for chatId: \(chatId), limit: \(limit), query: \(query ?? "none")")
//
//        let result = try await Amplify.API.query(request: request)
//
//        switch result {
//        case .success(let response):
//            print("Raw response: \(response.searchFiles)")
//            let fetchedFiles = response.searchFiles
//
//            if !fetchedFiles.isEmpty {
//                print("Files fetched successfully for chat \(chatId): \(fetchedFiles.count) files")
//                let allFiles = (fetchedFiles + self.files)
//                    .reduce(into: [DataFromFile]()) { uniqueFiles, file in
//                        if !uniqueFiles.contains(where: { $0.id == file.id }) && file.isDeleted != true {
//                            uniqueFiles.append(file)
//                        }
//                    }
//                self.files = allFiles.sorted { (file1, file2) -> Bool in
//                    guard let date1 = file1.createdAt, let date2 = file2.createdAt else { return false }
//                    return date1 < date2
//                }
//                print("Filtered and sorted files: \(self.files.count) files")
//            } else {
//                print("No files found for chat \(chatId).")
//                self.errorMessage = "No files found."
//            }
//
//        case .failure(let error):
//            print("Failed to fetch files for chat \(chatId): \(error)")
//            self.errorMessage = "Failed to fetch files: \(error)"
//        }
//
//    } catch let error as APIError {
//        print("Failed to fetch files for chat \(chatId): \(error)")
//        self.errorMessage = "Failed to fetch files: \(error)"
//    } catch {
//        print("Unexpected error: \(error)")
//        self.errorMessage = "Unexpected error occurred."
//    }
//
//    isLoading = false
//}
