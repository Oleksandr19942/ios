//
//  CreateMedicalRecordViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
import Amplify
@testable import _ndOpinion

@MainActor
final class CreateMedicalRecordViewModelTests: XCTestCase {

    private var sut: CreateMedicalRecordViewModel!

    override func setUp() async throws {
        try await super.setUp()
        sut = CreateMedicalRecordViewModel()
    }

    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertNil(sut.id)
        XCTAssertEqual(sut.title, "")
        XCTAssertEqual(sut.specialty, "")
        XCTAssertEqual(sut.reason, "")
        XCTAssertEqual(sut.notes, "")
        XCTAssertEqual(sut.attachments, [])
        XCTAssertFalse(sut.isSaving)
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - isRecordValid Tests

    func testIsRecordValid_EmptyFields_ReturnsFalse() {
        sut.title = ""
        sut.specialty = ""
        sut.reason = ""
        XCTAssertFalse(sut.isRecordValid)
    }

    func testIsRecordValid_OnlyTitle_ReturnsFalse() {
        sut.title = "Checkup"
        sut.specialty = ""
        sut.reason = ""
        XCTAssertFalse(sut.isRecordValid)
    }

    func testIsRecordValid_AllFieldsFilled_ReturnsTrue() {
        sut.title = "Checkup"
        sut.specialty = "Cardiology"
        sut.reason = "Chest pain"
        XCTAssertTrue(sut.isRecordValid)
    }

    func testIsRecordValid_WhitespaceOnly_ReturnsFalse() {
        sut.title = "   "
        sut.specialty = "  "
        sut.reason = "\t"
        XCTAssertFalse(sut.isRecordValid)
    }

    // MARK: - valueFor Tests

    func testValueFor_UnknownField_ReturnsEmpty() {
        let result = sut.valueFor(field: "unknown_field")
        XCTAssertEqual(result, "")
    }

    func testValueFor_Title_ReturnsTitleValue() {
        sut.title = "My Title"
        let result = sut.valueFor(field: MedicalRecordField.title.localized)
        XCTAssertEqual(result, "My Title")
    }

    func testValueFor_Specialty_ReturnsSpecialtyValue() {
        sut.specialty = "Neurology"
        let result = sut.valueFor(field: MedicalRecordField.specialty.localized)
        XCTAssertEqual(result, "Neurology")
    }

    func testValueFor_Reason_ReturnsReasonValue() {
        sut.reason = "Headache"
        let result = sut.valueFor(field: MedicalRecordField.reason.localized)
        XCTAssertEqual(result, "Headache")
    }

    // MARK: - setValue Tests

    func testSetValue_UnknownField_DoesNotChangeState() {
        sut.title = "Original"
        sut.setValue(for: "unknown_field", value: "New")
        XCTAssertEqual(sut.title, "Original")
    }

    func testSetValue_Title_UpdatesTitle() {
        sut.setValue(for: MedicalRecordField.title.localized, value: "New Title")
        XCTAssertEqual(sut.title, "New Title")
    }

    func testSetValue_Specialty_UpdatesSpecialty() {
        sut.setValue(for: MedicalRecordField.specialty.localized, value: "Dermatology")
        XCTAssertEqual(sut.specialty, "Dermatology")
    }

    func testSetValue_Reason_UpdatesReason() {
        sut.setValue(for: MedicalRecordField.reason.localized, value: "Skin rash")
        XCTAssertEqual(sut.reason, "Skin rash")
    }

    // MARK: - reset Tests

    func testReset_ClearsAllFields() {
        sut.id = "some-id"
        sut.title = "Title"
        sut.specialty = "Cardiology"
        sut.reason = "Reason"
        sut.notes = "Notes"
        sut.isSaving = true
        sut.errorMessage = "Error"

        sut.reset()

        XCTAssertNil(sut.id)
        XCTAssertEqual(sut.title, "")
        XCTAssertEqual(sut.specialty, "")
        XCTAssertEqual(sut.reason, "")
        XCTAssertEqual(sut.notes, "")
        XCTAssertFalse(sut.isSaving)
        XCTAssertNil(sut.errorMessage)
    }

    // MARK: - load Tests

    func testLoad_PreservesAttachmentLinkWhenFileIdMissing() {
        let attachment = customFilesType(
            fileId: nil,
            link: "https://example.com/existing.pdf",
            name: nil,
            thumbnail: nil,
            avatar: nil,
            type: "application/pdf",
            kind: nil,
            informationType: nil,
            structuredInformation: nil,
            description: nil
        )

        let record = MedicalRecord(
            id: "record-id",
            userId: "user-id",
            title: "Title",
            reason: "Reason",
            specialty: "Cardiology",
            notes: "Notes",
            attachments: [attachment],
            createdAt: Temporal.DateTime(Date()),
            owner: "owner-id"
        )

        sut.load(from: record, profileBirthday: nil)

        XCTAssertEqual(sut.attachments, ["https://example.com/existing.pdf"])
    }

    func testIsEditSaveEnabled_withoutSpecialty_enablesAfterEditableFieldChanges() {
        let record = MedicalRecord(
            id: "record-id",
            userId: "user-id",
            title: "Title",
            reason: "Reason",
            specialty: "",
            notes: "Notes",
            createdAt: Temporal.DateTime(Date()),
            owner: "owner-id"
        )

        sut.load(from: record, profileBirthday: nil)

        XCTAssertFalse(sut.isEditSaveEnabled)

        sut.notes = "Updated notes"
        XCTAssertTrue(sut.isEditSaveEnabled)
    }
}
