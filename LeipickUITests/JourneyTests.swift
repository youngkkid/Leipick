import XCTest
final class JourneyTests:XCTestCase {
 let app=XCUIApplication()
 func shot(_ name:String){let a=XCTAttachment(screenshot:XCUIScreen.main.screenshot());a.name=name;a.lifetime = .keepAlways; add(a)}
 func back(){let b=app.navigationBars.buttons.element(boundBy:0);XCTAssertTrue(b.waitForExistence(timeout:3));b.tap()}
 func testJourney() throws {
 continueAfterFailure=false;app.launchArguments=["-AppleLanguages","(en)","-AppleLocale","en_US"];app.launch()
 if app.buttons["begin"].waitForExistence(timeout:2){app.buttons["begin"].tap()}
 if !app.buttons["entry-Reading lamp"].exists { app.buttons["new"].tap();let label=app.textFields["recordName"];label.tap();label.typeText("Reading lamp");app.buttons["save"].tap() };let row=app.buttons["entry-Porcelain lamp"]
 if !row.exists {
 app.buttons["new"].tap();let name=app.textFields["recordName"];XCTAssertTrue(name.waitForExistence(timeout:3));name.tap();name.typeText("Porcelain lamp");app.buttons["save"].tap()
 }
 XCTAssertTrue(row.waitForExistence(timeout:5));shot("01-Desk");row.tap()
 XCTAssertTrue(app.buttons["tool1"].waitForExistence(timeout:4));shot("02-Inspection")
 app.buttons["tool1"].tap();app.buttons["check0"].tap();app.buttons["check1"].tap();sleep(1);shot("03-Checklist");back()
 app.buttons["tool2"].tap();sleep(1);shot("04-Comparison");back()
 app.buttons["tool3"].tap();sleep(1);if app.buttons["mark"].isHittable {app.buttons["mark"].tap()};shot("05-Offer");back()
 app.terminate();app.launch();XCTAssertTrue(row.waitForExistence(timeout:6));row.tap();app.buttons["edit"].tap();XCTAssertTrue(app.textFields["recordName"].waitForExistence(timeout:3));XCTAssertEqual(app.textFields["recordName"].value as? String,"Porcelain lamp");app.buttons["Cancel"].tap();back()
 app.buttons["settings"].tap();app.buttons["awards"].tap();XCTAssertTrue(app.staticTexts["Milestones"].firstMatch.waitForExistence(timeout:3));back();app.buttons["Privacy policy"].tap();XCTAssertTrue(app.webViews.firstMatch.waitForExistence(timeout:4))
 }
}