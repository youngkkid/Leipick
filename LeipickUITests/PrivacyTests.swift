import XCTest

final class PrivacyTests: XCTestCase {
 func testPublishedPolicyAndOfflineCopy() throws {
  let app = XCUIApplication()
  app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
  app.launch()
  if app.buttons["begin"].waitForExistence(timeout: 3) { app.buttons["begin"].tap() }
  XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 5))
  app.buttons["settings"].tap()
  app.buttons["Privacy policy"].tap()
  let web = app.webViews.firstMatch
  XCTAssertTrue(web.waitForExistence(timeout: 5))
  let heading = web.staticTexts["Privacy Policy"].firstMatch
  XCTAssertTrue(heading.waitForExistence(timeout: 15))
  let offlineMarker = web.staticTexts["Offline copy"].firstMatch
  XCTAssertFalse(offlineMarker.exists, "The network path fell back to the bundled page")
  app.buttons["privacyMode"].tap()
  XCTAssertTrue(offlineMarker.waitForExistence(timeout: 8))
  XCTAssertTrue(heading.exists)
  app.buttons["privacyMode"].tap()
  XCTAssertTrue(heading.waitForExistence(timeout: 15))
  XCTAssertFalse(offlineMarker.exists)
 }
}
