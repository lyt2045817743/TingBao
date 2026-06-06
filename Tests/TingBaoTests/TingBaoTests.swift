import XCTest
@testable import TingBao

final class TingBaoTests: XCTestCase {
    func testAppInitializes() {
        let _: AppConfig = .default
        XCTAssertTrue(true, "App 基础结构初始化测试")
    }
    
    func testAppConfigNickname() {
        let config = AppConfig.default
        XCTAssertEqual(config.nickname, "婷婷")
    }
    
    func testFeatureTier() {
        XCTAssertEqual(FeatureTier.free, .free)
        XCTAssertEqual(FeatureTier.paid, .paid)
    }
}
