//
//  CreateMedicalRecordViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.06.2025.
//

import Amplify
import FirebaseCrashlytics
import Foundation

@MainActor
final class CreateMedicalRecordViewModel: ObservableObject {
    static let maxAttachmentsPerRecord = 5

    @Published var id: String? = nil
    @Published var title: String = ""
    @Published var specialty: String = ""
    @Published var reason: String = ""
    @Published var notes: String = ""
    @Published var attachments: [String] = []
    @Published var selectedDate: Date = Date()
    @Published var isSaving: Bool = false
    @Published var didCreateRecord: Bool = false
    @Published var errorMessage: String?

    private var owner: String?
    private var userId: String?
    private var initialTitle: String = ""
    private var initialSpecialty: String = ""
    private var initialReason: String = ""
    private var initialNotes: String = ""
    private var initialDate: Date = Date()
    private(set) var initialAttachmentCount: Int = 0

    private let repository: MedicalRecordsRepository

    init(repository: MedicalRecordsRepository = DefaultMedicalRecordsRepository()) {
        self.repository = repository
    }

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
            errorMessage = "No logged in user"
            isSaving = false
            return false
        }

        let fileObjects = limitedAttachments.map { fileId in
            customFilesType(
                fileId: fileId,
                link: nil,
                name: nil,
                thumbnail: nil,
                avatar: nil,
                type: nil,
                kind: nil,
                informationType: nil,
                structuredInformation: nil,
                description: nil
            )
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
            var created = try await repository.createRecord(newRecord)
            medicalRecordsViewModel.upsertRecord(created)

            if !created.id.isEmpty && !limitedAttachments.isEmpty {
                let processedAttachments = await addAttachments(to: created.id, files: limitedAttachments)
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
        } catch {
            logError(error, context: "createRecord")
            isSaving = false
            return false
        }
    }

    func updateRecord(with attachments: [String], in medicalRecordsViewModel: MedicalRecordsViewModel) async -> Bool {
        guard let id else { return false }

        isSaving = true
        errorMessage = nil
        let limitedAttachments = Array(attachments.prefix(Self.maxAttachmentsPerRecord))

        let fileObjects = limitedAttachments.map { fileId in
            customFilesType(
                fileId: fileId,
                link: nil,
                name: nil,
                thumbnail: nil,
                avatar: nil,
                type: nil,
                kind: nil,
                informationType: nil,
                structuredInformation: nil,
                description: nil
            )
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
            var updated = try await repository.updateRecord(updatedRecord)
            medicalRecordsViewModel.upsertRecord(updated)

            if !limitedAttachments.isEmpty {
                let processedAttachments = await addAttachments(to: id, files: limitedAttachments)
                if let processedAttachments {
                    updated.attachments = processedAttachments
                    medicalRecordsViewModel.upsertRecord(updated)
                }
                isSaving = false
                return processedAttachments != nil
            }

            isSaving = false
            return true
        } catch {
            logError(error, context: "updateRecord")
            isSaving = false
            return false
        }
    }

    func addAttachments(to recordId: String, files: [String]) async -> [customFilesType?]? {
        let limitedFiles = Array(files.prefix(Self.maxAttachmentsPerRecord))

        do {
            return try await repository.addAttachments(recordId: recordId, files: limitedFiles)
        } catch {
            logError(error, context: "addAttachments")
            return nil
        }
    }

    func deleteAttachments(id: String) async -> Bool {
        do {
            try await repository.deleteAttachment(fileId: id)
            return true
        } catch {
            logError(error, context: "deleteAttachments")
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

    private func logError(_ error: Error, context: String) {
        let description: String
        if let repositoryError = error as? MedicalRecordsRepositoryError {
            description = repositoryError.message
        } else {
            description = error.localizedDescription
        }
        errorMessage = description
        Crashlytics.crashlytics().record(error: error)
        Crashlytics.crashlytics().log("\(context): \(description)")
    }
}

extension CreateMedicalRecordViewModel {
    func load(from record: MedicalRecord) {
        id = record.id
        title = record.title ?? ""
        specialty = record.specialty ?? ""
        reason = record.reason ?? ""
        notes = record.notes ?? ""
        selectedDate = record.createdAt?.foundationDate ?? Date()
        attachments = record.attachments?.compactMap { attachment in
            attachment?.link ?? attachment?.fileId
        } ?? []
        owner = record.owner
        userId = record.userId

        initialTitle = title
        initialSpecialty = specialty
        initialReason = reason
        initialNotes = notes
        initialDate = selectedDate
        initialAttachmentCount = attachments.count
    }
}
