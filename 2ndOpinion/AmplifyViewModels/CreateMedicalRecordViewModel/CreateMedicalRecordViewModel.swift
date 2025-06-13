//
//  CreateMedicalRecordViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.06.2025.
//

import Foundation
import Amplify

@MainActor
class CreateMedicalRecordViewModel: ObservableObject {
    @Published var id: String? = nil
    @Published var title: String = ""
    @Published var specialty: String = ""
    @Published var reason: String = ""
    @Published var notes: String = ""
    @Published var selectedDate: Date = Date()
    @Published var isSaving: Bool = false
    @Published var errorMessage: String?

    func createRecord(for userId: String, attachments: [String], in medicalRecordsViewModel: MedicalRecordsViewModel, completion: @escaping (Bool) -> Void) async {
        isSaving = true
        errorMessage = nil
        
        let fileObjects = attachments.map { fileId in
            customFilesType(fileId: fileId, link: nil, name: nil, thumbnail: nil, avatar: nil, type: nil, kind: nil, informationType: nil, structuredInformation: nil, description: nil)
        }

        let newRecord = MedicalRecord(
            userId: userId,
            title: title,
            reason: reason,
            specialty: specialty,
            notes: notes,
            attachments: fileObjects,
            createdAt: Temporal.DateTime(selectedDate)
        )

        do {
            let result = try await Amplify.API.mutate(request: .create(newRecord))

            switch result {
            case .success(let created):
                print("✅ Created MedicalRecord: \(created)")
                await MainActor.run {
                    medicalRecordsViewModel.localRecords.insert(created, at: 0)
                }
                let id = created.id
                if !id.isEmpty && !attachments.isEmpty {
                    let success = await self.addAttachments(to: id, files: attachments)
                    completion(success)
                } else {
                    completion(true)
                }

            case .failure(let error):
                print("❌ Create failed: \(error)")
                errorMessage = error.errorDescription
                completion(false)
            }
        } catch {
            print("❌ Unexpected error: \(error)")
            errorMessage = error.localizedDescription
            completion(false)
        }

        isSaving = false
    }
    
    func updateRecord(completion: @escaping (Bool) -> Void) async {
         guard let id = id else {
             completion(false)
             return
         }

         isSaving = true
         errorMessage = nil

         let updatedRecord = MedicalRecord(
             id: id,
             title: title,
             reason: reason,
             specialty: specialty,
             notes: notes,
             attachments: [],
             createdAt: Temporal.DateTime(selectedDate)
         )

         do {
             let result = try await Amplify.API.mutate(request: .update(updatedRecord))

             switch result {
             case .success(let updated):
                 print("✅ Updated MedicalRecord: \(updated)")
                 completion(true)
             case .failure(let error):
                 print("❌ Update failed: \(error)")
                 errorMessage = error.errorDescription
                 completion(false)
             }
         } catch {
             print("❌ Unexpected error: \(error)")
             errorMessage = error.localizedDescription
             completion(false)
         }
         isSaving = false
     }

    func addAttachments(to recordId: String, files: [String]) async -> Bool {
        let mutation = """
        mutation AddAttachments($medicalRecordId: String!, $files: [String]) {
          addAttachmentsToMedicalRecord(medicalRecordId: $medicalRecordId, files: $files) {
            id
            attachments {
              fileId
              link
              name
              thumbnail
              avatar
              type
              kind
              informationType
              structuredInformation
              description
            }
          }
        }
        """

        let request = GraphQLRequest<AddAttachmentsResponse>(
            document: mutation,
            variables: [
                "medicalRecordId": recordId,
                "files": files
            ],
            responseType: AddAttachmentsResponse.self
        )

        do {
            let response = try await Amplify.API.mutate(request: request)

            switch response {
            case .success(let updatedRecord):
                print("✅ Attachments updated: \(updatedRecord.attachments ?? [])")
                return true
            case .failure(let error):
                print("❌ Failed to add attachments: \(error)")
                errorMessage = error.errorDescription
                return false
            }
        } catch {
            print("❌ Unexpected error: \(error)")
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteAttachments(id: String) async -> Bool {
        let mutation = """
        mutation DeleteFile($id: String!) {
            deleteFile(id: $id)
        }
        """

        let variables: [String: Any] = ["id": id]

        let request = GraphQLRequest<DeleteFileResponse>(
            document: mutation,
            variables: variables,
            responseType: DeleteFileResponse.self
        )

        do {
            let response = try await Amplify.API.mutate(request: request)
            
            switch response {
            case .success(let result):
                if !result.deleteFile.isEmpty {
                    print("✅ File deleted: \(result.deleteFile)")
                    return true
                } else {
                    print("⚠️ deleteFile returned empty string")
                    return false
                }
                
            case .failure(let error):
                print("❌ Failed to delete file: \(error.localizedDescription)")
                print("Full error: \(error)")
                errorMessage = error.errorDescription
                return false
            }
            
        } catch {
            print("❌ Unexpected error while deleting file: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func reset() {
        id = nil
        title = ""
        reason = ""
        specialty = ""
        notes = ""
        selectedDate = Date()
        isSaving = false
        errorMessage = nil
    }
}

extension CreateMedicalRecordViewModel {
    func load(from record: MedicalRecord) {
        self.id = record.id
        self.title = record.title ?? ""
        self.specialty = record.specialty ?? ""
        self.reason = record.reason ?? ""
        self.notes = record.notes ?? ""
        self.selectedDate = record.createdAt?.foundationDate ?? Date()
//        self.attachments = record.attachments?.compactMap { $0.link } ?? []

    }
}
