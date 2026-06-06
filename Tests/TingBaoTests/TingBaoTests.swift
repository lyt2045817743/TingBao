import XCTest
@testable import TingBao

final class TingBaoTests: XCTestCase {
    
    func testAppConfigNickname() {
        let config = AppConfig.default
        XCTAssertEqual(config.nickname, "婷婷")
    }
    
    func testFeatureTierEnum() {
        XCTAssertEqual(FeatureTier.free, .free)
        XCTAssertEqual(FeatureTier.paid, .paid)
        XCTAssertNotEqual(FeatureTier.free, .paid)
    }
    
    func testFeatureProperties() {
        let cityFeature = Feature.llmCityHistory
        XCTAssertEqual(cityFeature.tier, .paid)
        XCTAssertEqual(cityFeature.category, .llm)
        XCTAssertGreaterThan(cityFeature.estimatedCostPerCall, 0)
    }
    
    func testRoomDefaultValues() {
        let room = Room(name: "书房")
        XCTAssertEqual(room.name, "书房")
        XCTAssertEqual(room.iconName, "house")
        XCTAssertEqual(room.colorHex, "#5856D6")
        XCTAssertEqual(room.sortIndex, 0)
    }
    
    func testItemFullLocation() {
        let room = Room(name: "书房")
        let item = Item(name: "电烙铁", locationDescription: "第二个抽屉", room: room)
        XCTAssertEqual(item.fullLocation, "书房 · 第二个抽屉")
    }
    
    func testItemFullLocationWithoutRoom() {
        let item = Item(name: "钥匙", locationDescription: "门口抽屉")
        XCTAssertEqual(item.fullLocation, "门口抽屉")
    }
    
    func testItemLowStock() {
        let item = Item(name: "盐", locationDescription: "厨房", quantity: 1, lowStockThreshold: 2)
        XCTAssertTrue(item.isLowStock)
        
        let item2 = Item(name: "糖", locationDescription: "厨房", quantity: 5, lowStockThreshold: 2)
        XCTAssertFalse(item2.isLowStock)
        
        let item3 = Item(name: "油", locationDescription: "厨房", quantity: 1, lowStockThreshold: nil)
        XCTAssertFalse(item3.isLowStock)
    }
    
    func testShoppingItemPriority() {
        XCTAssertEqual(ShoppingItem.Priority.high.rawValue, 1)
        XCTAssertEqual(ShoppingItem.Priority.medium.rawValue, 2)
        XCTAssertEqual(ShoppingItem.Priority.low.rawValue, 3)
    }
    
    func testVisitStatusEnum() {
        let all = VisitStatus.allCases
        XCTAssertEqual(all.count, 4)
        XCTAssertTrue(all.contains(.must))
        XCTAssertTrue(all.contains(.planned))
        XCTAssertTrue(all.contains(.visited))
        XCTAssertTrue(all.contains(.skipped))
    }
    
    func testExperienceTypeEnum() {
        let all = ExperienceType.allCases
        XCTAssertEqual(all.count, 4)
        XCTAssertNotNil(ExperienceType(rawValue: "place"))
        XCTAssertNotNil(ExperienceType(rawValue: "food"))
    }
    
    func testTripStatusEnum() {
        let all = TripStatus.allCases
        XCTAssertEqual(all.count, 3)
        XCTAssertEqual(TripStatus.planned.displayName, "计划中")
    }
    
    func testRuleBasedPostProcessor() {
        let processor = RuleBasedSpeechPostProcessor()
        let result = processor.process("那个电烙铁啊放在书房的抽屉里")
        XCTAssertFalse(result.contains("那个"))
        XCTAssertFalse(result.contains("啊"))
        XCTAssertTrue(result.contains("电烙铁"))
    }
    
    func testRuleBasedPostProcessorTrims() {
        let processor = RuleBasedSpeechPostProcessor()
        let result = processor.process("电烙铁")
        XCTAssertEqual(result, "电烙铁。")
    }
    
    func testItemLocationParser() {
        let parser = ItemLocationParser()
        let result = parser.parse("电烙铁放在书房的第二个抽屉")
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.itemName, "电烙铁")
        XCTAssertEqual(result?.roomName, "书房")
    }
    
    func testItemLocationParserWithFiller() {
        let parser = ItemLocationParser()
        let result = parser.parse("我有一个电烙铁放在书房的抽屉里")
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.itemName, "电烙铁")
    }
    
    func testShoppingItemParser() {
        let parser = ShoppingItemParser()
        let result = parser.parse("盐快用完了")
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.name, "盐")
    }
    
    func testShoppingItemParserHighPriority() {
        let parser = ShoppingItemParser()
        let result = parser.parse("急需要买电池")
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.priority, .high)
    }
    
    func testShoppingItemParserLowPriority() {
        let parser = ShoppingItemParser()
        let result = parser.parse("以后有空买点零食")
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.priority, .low)
    }
    
    func testUsageStatCountInMonth() {
        var stat = UsageStat(feature: .llmCityHistory)
        let today = Date()
        let key = UsageStat.dateKey(today)
        stat.dailyCounts[key] = 5
        XCTAssertEqual(stat.countInMonth(today), 5)
        XCTAssertEqual(stat.countOnDay(today), 5)
    }
    
    func testFeatureGateRecord() {
        let gate = FeatureGate()
        let initialCount = gate.usageStats[.llmCityHistory]?.totalCount ?? 0
        gate.record(.llmCityHistory)
        let newCount = gate.usageStats[.llmCityHistory]?.totalCount ?? 0
        XCTAssertEqual(newCount, initialCount + 1)
    }
    
    func testMockLLMProvider() async throws {
        let provider = MockLLMProvider(responseDelay: 0.01)
        let response = try await provider.chat(
            messages: [LLMMessage.user("请介绍西安的历史")],
            options: LLMOptions()
        )
        XCTAssertFalse(response.content.isEmpty)
        XCTAssertTrue(response.content.contains("城市") || response.content.contains("历史"))
    }
    
    func testTravelPrompts() {
        let messages = TravelPrompts.cityHistory(
            cityName: "西安",
            country: "中国",
            nickname: "婷婷"
        )
        XCTAssertEqual(messages.count, 2)
        XCTAssertEqual(messages[0].role, .system)
        XCTAssertEqual(messages[1].role, .user)
        XCTAssertTrue(messages[1].content.contains("西安"))
        XCTAssertTrue(messages[1].content.contains("婷婷"))
    }
    
    func testAppTextLocalized() {
        let nicknameText = AppText.welcomeMessage.localized
        XCTAssertTrue(nicknameText.contains("婷婷"))
    }
    
    func testAppTextSupportsCustomNickname() {
        let originalNickname = AppConfig.shared.nickname
        defer { AppConfig.shared.nickname = originalNickname }
        
        AppConfig.shared.nickname = "测试用户"
        XCTAssertTrue(AppText.welcomeMessage.localized.contains("测试用户"))
    }
    
    func testRoomListDefaultRoomsCount() {
        XCTAssertEqual(Room.defaultRooms.count, 7)
    }
    
    func testTagListDefaultTagsCount() {
        XCTAssertEqual(Tag.defaultTags.count, 8)
    }
    
    func testDefaultThemeColorScheme() {
        XCTAssertNil(ThemeConfig.system.colorScheme)
        XCTAssertEqual(ThemeConfig.light.colorScheme, .light)
        XCTAssertEqual(ThemeConfig.dark.colorScheme, .dark)
    }
}
