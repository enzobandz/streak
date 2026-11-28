import XCTest

/// End-to-end smoke tests on the simulator. Run from Xcode (Product > Test) or:
///   xcodebuild test -scheme Tuckaway -destination 'platform=iOS Simulator,name=iPhone 16'
final class TuckawayUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    func testLaunchShowsPlayAndOpensFirstLevel() {
        let app = XCUIApplication()
        app.launch()
        let play = app.buttons["play"]
        XCTAssertTrue(play.waitForExistence(timeout: 10))
        play.tap()
        XCTAssertTrue(app.buttons["Pause"].waitForExistence(timeout: 10), "game screen appears")
        XCTAssertTrue(app.buttons["Undo"].exists)
    }

    func testMenusReachable() {
        let app = XCUIApplication()
        app.launch()
        for name in ["Collection", "Shop", "Settings"] {
            let button = app.buttons[name]
            XCTAssertTrue(button.waitForExistence(timeout: 10), "\(name) tile")
            button.tap()
            XCTAssertTrue(app.navigationBars[name].waitForExistence(timeout: 5))
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
    }

    func testScreenshots() {
        // Captures App Store screenshot candidates as test attachments.
        let app = XCUIApplication()
        app.launch()
        attach(app, "01-home")
        app.buttons["play"].tap()
        sleep(2)
        attach(app, "02-level")
    }

    private func attach(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
