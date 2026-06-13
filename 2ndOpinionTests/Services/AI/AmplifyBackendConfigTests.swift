import XCTest
@testable import _ndOpinion

final class AmplifyBackendConfigTests: XCTestCase {
    func testSendMessageStreamURL_LoadsConfiguredLambdaURL() {
        guard let url = AmplifyBackendConfig.sendMessageStreamURL() else {
            XCTFail("Expected sendMessageStreamURL to be configured in amplify outputs.")
            return
        }

        XCTAssertEqual(url.scheme, "https")
        XCTAssertTrue(url.host?.contains("lambda-url") == true)
        XCTAssertTrue(url.absoluteString.hasSuffix("/"))
    }
}
