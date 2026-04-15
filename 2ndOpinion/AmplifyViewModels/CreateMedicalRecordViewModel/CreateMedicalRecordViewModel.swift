//
//  CreateMedicalRecordViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.06.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
class CreateMedicalRecordViewModel: ObservableObject {
    static let maxAttachmentsPerRecord = 5

    @Published var id: String? = nil
    @Published var title: String = ""
    @Published var specialty: String = ""
    @Published var reason: String = ""
    @Published var notes: String = ""
    @Published var attachments: [String] = []
    @Published var selectedDate: Date = Date()
    private var owner: String?
    private var userId: String?
    private var initialTitle: String = ""
    private var initialSpecialty: String = ""
    private var initialReason: String = ""
    private var initialNotes: String = ""
    private var initialDate: Date = Date()
    private(set) var initialAttachmentCount: Int = 0
    @Published var isSaving: Bool = false
    @Published var didCreateRecord: Bool = false
    @Published var errorMessage: String?
    @Published var isShowingNewRecordView = false
    @Published var isEditingRecord = false
    
    var isRecordValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !specialty.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var hasChangesFromInitial: Bool {
        title != initialTitle ||
        specialty != initialSpecialty ||
        reason != initialReason ||
        notes != initialNotes ||
        !Calendar.current.isDate(selectedDate, inSameDayAs: initialDate)
    }
    
    func valueFor(field: String) -> String {
        guard let key = MedicalRecordField.fromLocalized(field) else { return "" }
        switch key {
        case .title: return title
        case .specialty: return specialty
        case .reason: return reason
        }
    }

    func setValue(for field: String, value: String) {
        guard let key = MedicalRecordField.fromLocalized(field) else { return }
        switch key {
        case .title: title = value
        case .specialty: specialty = value
        case .reason: reason = value
        }
    }

    func createRecord(for userId: String, attachments: [String], in medicalRecordsViewModel: MedicalRecordsViewModel) async -> Bool {
        isSaving = true
        errorMessage = nil
        let limitedAttachments = Array(attachments.prefix(Self.maxAttachmentsPerRecord))
        
        guard let ownerId = await getOwnerId() else {
            Crashlytics.crashlytics().log("createRecord failed: no logged in user")
            print("No logged in user")
            errorMessage = "No logged in user"
            isSaving = false
            return false
        }
        
        let fileObjects = limitedAttachments.map { fileId in
            customFilesType(fileId: fileId, link: nil, name: nil, thumbnail: nil, avatar: nil, type: nil, kind: nil, informationType: nil, structuredInformation: nil, description: nil)
        }
        
        let newRecord = MedicalRecord(
            userId: userId,
            title: title,
            reason: reason,
            specialty: specialty,
            notes: notes,
            attachments: fileObjects,
            createdAt: Temporal.DateTime(selectedDate),
            owner: ownerId
        )
        
        do {
            let result = try await Amplify.API.mutate(request: .create(newRecord))
            
            switch result {
            case .success(var created):
                print("✅ Created MedicalRecord: \(created)")
                medicalRecordsViewModel.upsertRecord(created)

                if !created.id.isEmpty && !limitedAttachments.isEmpty {
                    let processedAttachments = await self.addAttachments(to: created.id, files: limitedAttachments)
                    if let processedAttachments {
                        created.attachments = processedAttachments
                        medicalRecordsViewModel.upsertRecord(created)
                        didCreateRecord = true
                    }
                    isSaving = false
                    return processedAttachments != nil
                }
                didCreateRecord = true
                isSaving = false
                return true
                
            case .failure(let error):
                Crashlytics.crashlytics().log("Failed to create medical record: \(error.errorDescription)")
                Crashlytics.crashlytics().record(error: error)
                errorMessage = error.errorDescription
                isSaving = false
                return false
            }
        } catch {
            Crashlytics.crashlytics().log("Unexpected error in createRecord: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
            errorMessage = error.localizedDescription
            isSaving = false
            return false
        }
    }
    
    @MainActor
    func updateRecord(with attachments: [String], in medicalRecordsViewModel: MedicalRecordsViewModel) async -> Bool {
        guard let id = id else { return false }
        isSaving = true
        errorMessage = nil
        let limitedAttachments = Array(attachments.prefix(Self.maxAttachmentsPerRecord))

        let fileObjects = limitedAttachments.map { fileId in
            customFilesType(fileId: fileId, link: nil, name: nil, thumbnail: nil, avatar: nil, type: nil, kind: nil, informationType: nil, structuredInformation: nil, description: nil)
        }

        let updatedRecord = MedicalRecord(
            id: id,
            userId: userId,
            title: title,
            reason: reason,
            specialty: specialty,
            notes: notes,
            attachments: fileObjects,
            createdAt: Temporal.DateTime(selectedDate),
            owner: owner
        )

        do {
            let result = try await Amplify.API.mutate(request: .update(updatedRecord))

            switch result {
            case .success(var updated):
                print("✅ Updated MedicalRecord: \(updated)")
                medicalRecordsViewModel.upsertRecord(updated)

                if !limitedAttachments.isEmpty {
                    let processedAttachments = await addAttachments(to: id, files: limitedAttachments)
                    if let processedAttachments {
                        updated.attachments = processedAttachments
                        medicalRecordsViewModel.upsertRecord(updated)
                    }
                    isSaving = false
                    return processedAttachments != nil
                } else {
                    isSaving = false
                    return true
                }

            case .failure(let error):
                Crashlytics.crashlytics().log("Failed to update medical record: \(error.errorDescription)")
                Crashlytics.crashlytics().record(error: error)
                errorMessage = error.errorDescription
                isSaving = false
                return false
            }
        } catch {
            Crashlytics.crashlytics().log("Unexpected error in updateRecord: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
            errorMessage = error.localizedDescription
            isSaving = false
            return false
        }
    }

    func addAttachments(to recordId: String, files: [String]) async -> [customFilesType?]? {
        let limitedFiles = Array(files.prefix(Self.maxAttachmentsPerRecord))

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
                "files": limitedFiles
            ],
            responseType: AddAttachmentsResponse.self
        )

        do {
            let response = try await Amplify.API.mutate(request: request)

            switch response {
            case .success(let updatedRecord):
                print("✅ Attachments updated: \(updatedRecord.attachments ?? [])")
                return updatedRecord.attachments
            case .failure(let error):
                Crashlytics.crashlytics().log("Failed to add attachments: \(error.errorDescription)")
                Crashlytics.crashlytics().record(error: error)
                errorMessage = error.errorDescription
                return nil
            }
        } catch {
            Crashlytics.crashlytics().log("Unexpected error in addAttachments: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
            errorMessage = error.localizedDescription
            return nil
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
                    Crashlytics.crashlytics().log("deleteAttachments warning: deleteFile returned empty string")
                    print("⚠️ deleteFile returned empty string")
                    return false
                }
                
            case .failure(let error):
                Crashlytics.crashlytics().log("Failed to delete attachment: \(error.errorDescription)")
                Crashlytics.crashlytics().record(error: error)
                errorMessage = error.errorDescription
                return false
            }
            
        } catch {
            Crashlytics.crashlytics().log("Unexpected error in deleteAttachments: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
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
        owner = nil
        userId = nil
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
        self.attachments = record.attachments?.compactMap { attachment in
            attachment?.link ?? attachment?.fileId
        } ?? []
        self.owner = record.owner
        self.userId = record.userId

        self.initialTitle = self.title
        self.initialSpecialty = self.specialty
        self.initialReason = self.reason
        self.initialNotes = self.notes
        self.initialDate = self.selectedDate
        self.initialAttachmentCount = self.attachments.count
    }
}
