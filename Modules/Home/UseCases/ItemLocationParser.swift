import Foundation

struct ItemLocationParseResult: Equatable {
    let itemName: String
    let roomName: String?
    let locationDescription: String
    let fullText: String
}

final class ItemLocationParser {
    private let locationMarkers: [String] = [
        "放在", "在", "放到", "放到", "搁", "摆", "扔", "藏", "收纳到"
    ]
    
    private let roomKeywords: [String: String] = [
        "客厅": "客厅", "卧室": "卧室", "厨房": "厨房", "书房": "书房",
        "卫生间": "卫生间", "洗手间": "卫生间", "厕所": "卫生间", "浴室": "卫生间",
        "储物间": "储物间", "储物室": "储物间", "储藏室": "储物间",
        "阳台": "阳台", "玄关": "玄关", "走廊": "走廊", "车库": "车库"
    ]
    
    func parse(_ text: String) -> ItemLocationParseResult? {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        
        var workingText = cleaned
        var roomName: String? = nil
        
        for (keyword, mapped) in roomKeywords {
            if workingText.contains(keyword) {
                roomName = mapped
                break
            }
        }
        
        let itemName = extractItemName(from: workingText)
        let location = extractLocation(from: workingText, roomName: roomName)
        
        guard !itemName.isEmpty, !location.isEmpty else { return nil }
        
        return ItemLocationParseResult(
            itemName: itemName,
            roomName: roomName,
            locationDescription: location,
            fullText: cleaned
        )
    }
    
    private func extractItemName(from text: String) -> String {
        var itemName = text
        for marker in locationMarkers {
            if let range = itemName.range(of: marker) {
                itemName = String(itemName[..<range.lowerBound])
                break
            }
        }
        itemName = itemName.replacingOccurrences(of: "我买了", with: "")
        itemName = itemName.replacingOccurrences(of: "我有一个", with: "")
        itemName = itemName.replacingOccurrences(of: "有一个", with: "")
        itemName = itemName.replacingOccurrences(of: "买了一", with: "")
        itemName = itemName.replacingOccurrences(of: "买了", with: "")
        itemName = itemName.replacingOccurrences(of: "的是", with: "")
        itemName = itemName.replacingOccurrences(of: "的", with: "")
        itemName = itemName.trimmingCharacters(in: .whitespacesAndNewlines)
        return itemName
    }
    
    private func extractLocation(from text: String, roomName: String?) -> String {
        var location = ""
        for marker in locationMarkers {
            if let range = text.range(of: marker) {
                location = String(text[range.upperBound...])
                break
            }
        }
        location = location.trimmingCharacters(in: .whitespacesAndNewlines)
        location = location.replacingOccurrences(of: "的", with: "")
        location = location.replacingOccurrences(of: "里", with: "")
        location = location.replacingOccurrences(of: "上", with: "")
        location = location.replacingOccurrences(of: "中", with: "")
        location = location.replacingOccurrences(of: "。", with: "")
        if let room = roomName {
            location = location.replacingOccurrences(of: room, with: "")
        }
        location = location.trimmingCharacters(in: .whitespacesAndNewlines)
        return location.isEmpty ? (roomName ?? "未指定") : location
    }
}

struct ShoppingItemParseResult: Equatable {
    let name: String
    let priority: ShoppingItem.Priority
}

final class ShoppingItemParser {
    private let lowPriorityKeywords: [String] = ["不急", "以后", "有空", "顺便", "慢慢"]
    private let highPriorityKeywords: [String] = ["急", "马上", "赶紧", "快", "立刻", "急需"]
    private let buyKeywords: [String] = ["买", "买一个", "买点"]
    private let lowStockKeywords: [String] = ["快用完", "用完了", "没有了", "缺", "用完", "不够"]
    
    func parse(_ text: String) -> ShoppingItemParseResult? {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        
        var name = cleaned
        for keyword in buyKeywords {
            name = name.replacingOccurrences(of: keyword, with: "")
        }
        for keyword in lowStockKeywords {
            name = name.replacingOccurrences(of: keyword, with: "")
        }
        for keyword in highPriorityKeywords {
            name = name.replacingOccurrences(of: keyword, with: "")
        }
        for keyword in lowPriorityKeywords {
            name = name.replacingOccurrences(of: keyword, with: "")
        }
        name = name.replacingOccurrences(of: "要", with: "")
        name = name.replacingOccurrences(of: "需要", with: "")
        name = name.replacingOccurrences(of: "记得", with: "")
        name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        name = name.trimmingCharacters(in: CharacterSet(charactersIn: "，。！？、 "))
        
        guard !name.isEmpty else { return nil }
        
        var priority: ShoppingItem.Priority = .medium
        let lower = text.lowercased()
        if highPriorityKeywords.contains(where: { lower.contains($0) }) {
            priority = .high
        } else if lowPriorityKeywords.contains(where: { lower.contains($0) }) {
            priority = .low
        }
        
        return ShoppingItemParseResult(name: name, priority: priority)
    }
}
