import XCTest
@testable import _ndOpinion

final class BackendStreamSSEParserTests: XCTestCase {
    func testErrorMessage_ExtractsServerError() {
        let payload = #"{"error":"message, chatId, userId are required"}"#

        XCTAssertEqual(
            BackendStreamSSEParser.errorMessage(from: payload),
            "message, chatId, userId are required"
        )
    }

    func testErrorMessage_ReturnsNilForNonErrorPayload() {
        let payload = #"{"text":"Hello"}"#

        XCTAssertNil(BackendStreamSSEParser.errorMessage(from: payload))
    }

    func testIsToolActivityPayload_DetectsToolEvent() {
        let payload = #"{"tool":{"name":"AdditionInformationFromAttachedFile","status":"start"}}"#

        XCTAssertTrue(BackendStreamSSEParser.isToolActivityPayload(payload))
    }

    func testIsToolActivityPayload_ReturnsFalseForTextEvent() {
        let payload = #"{"text":"Analyzing attachment"}"#

        XCTAssertFalse(BackendStreamSSEParser.isToolActivityPayload(payload))
    }

    func testTextUpdate_AppendsDelta() {
        let payload = #"{"delta":" world"}"#

        let update = BackendStreamSSEParser.textUpdate(from: payload, accumulated: "Hello")

        XCTAssertEqual(update?.fullText, "Hello world")
        XCTAssertEqual(update?.delta, " world")
    }

    func testTextUpdate_MergesFullTextPrefix() {
        let payload = #"{"text":"Hello there"}"#

        let update = BackendStreamSSEParser.textUpdate(from: payload, accumulated: "Hello")

        XCTAssertEqual(update?.fullText, "Hello there")
        XCTAssertEqual(update?.delta, " there")
    }

    func testTextUpdate_UsesOpenAIChoicesFormat() {
        let payload = """
        {"choices":[{"delta":{"content":" reply"}}]}
        """

        let update = BackendStreamSSEParser.textUpdate(from: payload, accumulated: "Assistant")

        XCTAssertEqual(update?.fullText, "Assistant reply")
        XCTAssertEqual(update?.delta, " reply")
    }

    func testTextUpdate_TreatsPlainTextAsDelta() {
        let update = BackendStreamSSEParser.textUpdate(from: "plain chunk", accumulated: "Start")

        XCTAssertEqual(update?.fullText, "Startplain chunk")
        XCTAssertEqual(update?.delta, "plain chunk")
    }

    func testTextUpdate_ExtractsToolResultText() {
        let payload = #"{"tool":{"name":"AdditionInformationFromAttachedFile","result":"Extracted lab values"}}"#

        let update = BackendStreamSSEParser.textUpdate(from: payload, accumulated: "")

        XCTAssertEqual(update?.fullText, "Extracted lab values")
        XCTAssertEqual(update?.delta, "Extracted lab values")
    }
}
