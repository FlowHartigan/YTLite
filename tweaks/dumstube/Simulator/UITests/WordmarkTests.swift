import XCTest

final class WordmarkTests: XCTestCase {
    private func assertHartzTube(_ app: XCUIApplication) {
        let logo = app.descendants(matching: .any)["fixture-logo"]
        let visible = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", "HartzTube"), object: logo)
        XCTAssertEqual(XCTWaiter.wait(for: [visible], timeout: 10), .completed)
        XCTAssertEqual(app.descendants(matching: .any)["unrelated"].label, "Unrelated image")
        let inspect = app.buttons["inspect"]
        inspect.tap()
        XCTAssertEqual(inspect.value as? String, "red badge")
    }

    func testColdRelaunchKeepsWordmark() {
        let app = XCUIApplication()
        app.launch()
        assertHartzTube(app)
        app.terminate()
        app.launch()
        assertHartzTube(app)
    }

    func testNativeReassignmentAndHeaderReconstruction() {
        let app = XCUIApplication()
        app.launch()
        assertHartzTube(app)
        app.buttons["reload-logo"].tap()
        assertHartzTube(app)
        app.buttons["recreate"].tap()
        assertHartzTube(app)
        XCUIDevice.shared.press(.home)
        app.activate()
        assertHartzTube(app)
    }
}
