import XCTest
@testable import _ndOpinion

final class AIStreamErrorUserFacingTests: XCTestCase {
    func testUserFacingDescription_MapsAttachmentOnlyValidationError() {
        let error = AIStreamError.server("either a message or files are required")

        XCTAssertEqual(
            error.userFacingDescription,
            "The server does not yet support attachment-only messages. A backend update is required."
        )
    }

    func testUserFacingDescription_PreservesUnknownServerMessage() {
        let error = AIStreamError.server("Upstream model timeout")

        XCTAssertEqual(error.userFacingDescription, "Upstream model timeout")
    }

    func testStreamUserFacingDescription_UsesAIStreamErrorMapping() {
        let error: Error = AIStreamError.server("message, chatId, userId are required")

        XCTAssertEqual(
            error.streamUserFacingDescription,
            "The server does not yet support attachment-only messages. A backend update is required."
        )
    }

    func testStreamUserFacingDescription_FallsBackToLocalizedDescription() {
        struct SampleError: LocalizedError {
            var errorDescription: String? { "Network connection lost." }
        }

        let error: Error = SampleError()

        XCTAssertEqual(error.streamUserFacingDescription, "Network connection lost.")
    }
}
