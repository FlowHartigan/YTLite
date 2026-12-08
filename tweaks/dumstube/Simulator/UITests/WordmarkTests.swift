import XCTest

final class WordmarkTests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    private func assertHartzTube(_ app: XCUIApplication) {
        let logo = app.descendants(matching: .any)["fixture-logo"]
        let visible = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", "HartzTube"), object: logo)
        XCTAssertEqual(XCTWaiter.wait(for: [visible], timeout: 10), .completed, "Native title was not replaced")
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

    func testAnonymousNativeTitleOnRelaunchAndRefresh() {
        let app = XCUIApplication()
        app.launchArguments = ["--anonymous-title"]
        app.launch()
        assertHartzTube(app)
        app.buttons["reload-logo"].tap()
        assertHartzTube(app)
        app.buttons["recreate"].tap()
        assertHartzTube(app)
        app.terminate()
        app.launch()
        assertHartzTube(app)
    }

    func testExactNativeTextTitle() {
        let app = XCUIApplication()
        app.launchArguments = ["--text-title"]
        app.launch()
        let label = app.staticTexts["fixture-native-text"]
        XCTAssertTrue(label.waitForExistence(timeout: 5))
        XCTAssertEqual(label.label, "HartzTube")
    }
}
