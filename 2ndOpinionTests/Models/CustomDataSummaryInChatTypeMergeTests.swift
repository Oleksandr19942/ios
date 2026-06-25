import XCTest
@testable import _ndOpinion

final class CustomDataSummaryInChatTypeMergeTests: XCTestCase {
    func testMerging_PrefersFailedOverPending() {
        let pending = makeSummary(status: .pending)
        let failed = makeSummary(status: .failed)

        XCTAssertTrue(pending.merging(with: failed).isFailed)
    }

    func testMerging_PrefersCompletedOverPending() {
        let pending = makeSummary(status: .pending)
        let completed = makeSummary(status: .completed)

        XCTAssertTrue(pending.merging(with: completed).isCompleted)
    }

    func testMerging_KeepsFailedWhenIncomingPending() {
        let failed = makeSummary(status: .failed)
        let pending = makeSummary(status: .pending)

        XCTAssertTrue(failed.merging(with: pending).isFailed)
    }

    private func makeSummary(status: SummeryInChatStatus) -> CustomDataSummaryInChatType {
        CustomDataSummaryInChatType(
            id: "summary-1",
            title: "SOAP",
            status: status.rawValue
        )
    }
}
