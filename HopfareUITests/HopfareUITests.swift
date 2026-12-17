import XCTest

final class HopfareUITests: XCTestCase {
    func testFiveScreenJourney() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["Where to?"].tap()
        app.buttons.containing(.staticText, identifier: "DUMBO, Brooklyn").firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Hop off at Canal St."].waitForExistence(timeout: 5))
        app.buttons["Compare"].tap()
        XCTAssertTrue(app.staticTexts["A smarter trade-off."].exists)
        app.buttons.containing(.staticText, identifier: "Prince St").firstMatch.tap()
        app.buttons["Use this pickup"].tap()
        XCTAssertTrue(app.staticTexts["Hop off at Prince St."].exists)
        XCTAssertTrue(app.staticTexts["$21.60"].exists)
        app.buttons["Let’s hop"].tap()
        XCTAssertTrue(app.staticTexts["Next stop: savings."].exists)
        app.buttons["I’m at Prince St"].tap()
        XCTAssertTrue(app.buttons["Continue in Uber"].exists)
        XCTAssertTrue(app.staticTexts["$16.80 saved. Nice move."].exists)
        app.buttons["Plan another hop"].tap()
        XCTAssertTrue(app.buttons["Where to?"].exists)
    }
}
