import Foundation

enum AppText {
    case homeTabTitle
    case travelTabTitle
    case inspirationTabTitle
    case profileTabTitle
    case welcomeMessage
    case itemSavedToast
    case itemNotFound
    case recordNewItem
    case findItem
    case shoppingList
    case addShoppingItem
    case cancel
    case save
    case delete
    case edit
    case confirm
    case retry
    case settings
    case usageStats
    case nickname
    case llmProvider
    case llmApiKey
    case theme
    case importData
    case exportData
    case about
    
    var localized: String {
        switch self {
        case .homeTabTitle: return "的家"
        case .travelTabTitle: return "旅行"
        case .inspirationTabTitle: return "灵感"
        case .profileTabTitle: return "我的"
        case .welcomeMessage: return "\(AppConfig.shared.nickname)，欢迎回来"
        case .itemSavedToast: return "已记录"
        case .itemNotFound: return "找不到物品"
        case .recordNewItem: return "记录物品位置"
        case .findItem: return "找物"
        case .shoppingList: return "购物清单"
        case .addShoppingItem: return "加入购物清单"
        case .cancel: return "取消"
        case .save: return "保存"
        case .delete: return "删除"
        case .edit: return "编辑"
        case .confirm: return "确认"
        case .retry: return "重试"
        case .settings: return "设置"
        case .usageStats: return "用量统计"
        case .nickname: return "昵称"
        case .llmProvider: return "AI 服务"
        case .llmApiKey: return "API Key"
        case .theme: return "主题"
        case .importData: return "导入数据"
        case .exportData: return "导出数据"
        case .about: return "关于"
        }
    }
}

enum HomeText {
    case title
    case emptyItemsMessage
    case emptyShoppingMessage
    case addItem
    case addRoom
    case addTag
    
    var localized: String {
        switch self {
        case .title: return "婷婷的家"
        case .emptyItemsMessage: return "还没有物品，点击添加第一个吧"
        case .emptyShoppingMessage: return "购物清单是空的"
        case .addItem: return "添加物品"
        case .addRoom: return "添加房间"
        case .addTag: return "添加标签"
        }
    }
}

enum TravelText {
    case title
    case addTrip
    case addCity
    case addPlace
    case addExperience
    
    var localized: String {
        switch self {
        case .title: return "婷婷的旅行"
        case .addTrip: return "添加旅行"
        case .addCity: return "添加城市"
        case .addPlace: return "添加景点"
        case .addExperience: return "记录见闻"
        }
    }
}
