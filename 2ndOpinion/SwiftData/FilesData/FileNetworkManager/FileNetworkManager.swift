//
//  FileNetworkManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
//

import SwiftUI
import Amplify
import FirebaseCrashlytics

final class FileNetworkManager: FileNetworkService {
    func fetchFiles(byUserId userId: String, query: String? = nil, limit: Int? = nil) async throws -> [DataFromFile] {
        let customQuery = """
        query SearchFiles($userId: String!, $query: String, $limit: Int) {
            searchFiles(userId: $userId, query: $query, limit: $limit) {
                id
                name
                structuredInformation
                description
                type
                path
                thumbnail
                avatar 
                owner
                createdAt
                updatedAt
                chatId
                messageId
                isDeleted
            }
        }
        """
        
        var variables: [String: Any] = ["userId": userId]
        if let query = query { variables["query"] = query }
        if let limit = limit { variables["limit"] = limit }
        
        let request = GraphQLRequest<[DataFromFile]>(
            document: customQuery,
            variables: variables,
            responseType: [DataFromFile].self,
            decodePath: "searchFiles"
        )
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let files):
                let filteredFiles = files.filter { $0.isDeleted != true }
                print("✅ Successfully fetched \(filteredFiles.count) files (before filtering: \(files.count)).")
                return filteredFiles
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Error in fetchFiles(byUserId:): \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchFiles(byUserId:): \(error.localizedDescription)")
            throw error
        }
    }
    
    func deleteFile(fileId: String) async throws {
        print("🗑️ Deleting file with id: \(fileId)")
        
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
            case .success:
                print("✅ Successfully deleted file with id: \(fileId)")
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Error in deleteFile(fileId:): \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in deleteFile(fileId:): \(error.localizedDescription)")
            throw error
        }
    }
}
