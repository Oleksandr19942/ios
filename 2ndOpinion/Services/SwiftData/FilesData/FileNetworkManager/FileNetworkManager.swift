//
//  FileNetworkManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

final class FileNetworkManager: FileNetworkService {
    func fetchFiles(byUserId userId: String) async throws -> [DataFromFile] {
        let request = GraphQLRequest<DataFromFile>.list(
            DataFromFile.self,
            where: DataFromFile.keys.userId == userId && DataFromFile.keys.isDeleted != true
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let files):
                return Array(files)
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

    func fetchFiles(byChatId chatId: String) async throws -> [DataFromFile] {
        let request = GraphQLRequest<DataFromFile>.list(
            DataFromFile.self,
            where: DataFromFile.keys.chatId == chatId && DataFromFile.keys.isDeleted != true
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let files):
                return Array(files)
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Error in fetchFiles(byChatId:): \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchFiles(byChatId:): \(error.localizedDescription)")
            throw error
        }
    }
    
    func deleteFile(fileId: String) async throws {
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
