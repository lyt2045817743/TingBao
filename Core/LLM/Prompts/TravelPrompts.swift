import Foundation

enum TravelPrompts {
    static func cityHistory(cityName: String, country: String? = nil, nickname: String) -> [LLMMessage] {
        let location = country.map { "\(cityName)（\($0)）" } ?? cityName
        return [
            .system("""
                你是一名专业且亲切的文化向导，擅长用生动、温暖的语言介绍城市的历史与文化。
                你的回复要：
                - 适合读者快速阅读（结构清晰，段落分明）
                - 用第二人称"你"或直接称呼读者
                - 字数控制在 300-500 字之间
                - 包含：建城历史、3-5 个重要历史事件、文化特色、现代地位
                """),
            .user("\(nickname) 即将访问或正在访问「\(location)」这座城市。请为她介绍这座城市的历史背景。")
        ]
    }
    
    static func placeHistory(placeName: String, category: PlaceCategory, nickname: String) -> [LLMMessage] {
        return [
            .system("""
                你是一名专业且亲切的文化向导，擅长介绍景点、餐厅、博物馆等地点的历史与特色。
                你的回复要：
                - 适合读者快速阅读（结构清晰，段落分明）
                - 用第二人称"你"或直接称呼读者
                - 字数控制在 200-400 字之间
                - 包含：建造/创立背景、特色看点、参观建议（如果是博物馆或景点）
                """),
            .user("\(nickname) 想知道「\(placeName)」（\(category.displayName)）的背景介绍。")
        ]
    }
    
    static func experienceIntroduction(title: String, type: ExperienceType, userNotes: String?, nickname: String) -> [LLMMessage] {
        let typeContext: String
        switch type {
        case .place: typeContext = "地点"
        case .object: typeContext = "物品（可能是文物、纪念品、特别的物件）"
        case .food: typeContext = "美食/食物"
        case .event: typeContext = "事件/活动"
        }
        
        let notesSection: String
        if let notes = userNotes, !notes.isEmpty {
            notesSection = "\n\n她的笔记：\n\(notes)"
        } else {
            notesSection = ""
        }
        
        return [
            .system("""
                你是一名知识渊博的文化向导，擅长介绍旅行中遇到的各种事物。
                你的回复要：
                - 适合读者快速了解（结构清晰，重点突出）
                - 用第二人称"你"或直接称呼读者
                - 字数控制在 150-300 字之间
                - 根据物品类型调整侧重点：物品讲来历/工艺/意义；美食讲起源/做法/文化
                """),
            .user("\(nickname) 在旅行中遇到一个\(typeContext)：「\(title)」\(notesSection)\n\n请为她介绍这个东西。")
        ]
    }
}
