import XCTest
@testable import KleroSDK

final class KleroSDKTests: XCTestCase {
    func testConfigInitialization() {
        let config = KleroConfig(projectSlug: "test-project")
        XCTAssertEqual(config.projectSlug, "test-project")
    }
}
