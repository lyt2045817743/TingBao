import XCTest

final class TingBaoUITests: XCTestCase {
    func testAppLaunch() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.exists, "App 应该成功启动")
    }
    
    func testTabsExist() throws {
        let app = XCUIApplication()
        app.launch()
        
        XCTAssertTrue(app.tabBars.firstMatch.exists, "应该有 Tab Bar")
    }
}
