import XCTest
@testable import DiskCleaner

final class L10nTests: XCTestCase {
    @MainActor
    func testViewModelForwardsAllConfirmationArguments() {
        let model = CleanerViewModel()
        model.setLanguage(.english)
        let more = model.localizedFormat("confirm.more", 12)
        let message = model.localizedFormat("confirm.message", "Safe", "1 GB", "Caches", more)

        XCTAssertEqual(more, "\n…and 12 more items")
        XCTAssertTrue(message.contains("Current tab: Safe"))
        XCTAssertTrue(message.contains("Clean about 1 GB"))
        XCTAssertTrue(message.contains("Caches"))
        XCTAssertTrue(message.contains("12 more items"))
    }

    func testCleanResultFormatsIntegerAndObjectArguments() {
        let message = L10n.format(
            "clean.result",
            language: .simplifiedChinese,
            arguments: [2, 1, "512 MB", "完成"]
        )

        XCTAssertEqual(message, "成功 2 项，失败 1 项\n约释放 512 MB\n\n完成")
    }
}
