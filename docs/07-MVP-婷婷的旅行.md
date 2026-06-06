# 07 · MVP 模块设计：婷婷的旅行

> 本文档详细设计第二个 MVP 模块——「婷婷的旅行」。  
> V1.0 是**简化版**：城市/地点输入 + 历史背景介绍 + 见闻/美食记录 + AI 介绍。

---

## 7.1 模块愿景

> **「让婷婷在旅行中，每一个去过的地方、每尝过的美食、每件看到的物品，都能被记住并被理解。」**

### 7.1.1 核心场景
1. **行前**：告诉婷婷要去的城市/景点，AI 介绍历史背景
2. **行中**：到了某个博物馆，看到一件文物 → 拍/输入 → AI 介绍这是什么
3. **行中**：吃了一碗面 → 记录 → AI 介绍这个美食的故事
4. **行后**：时间线回顾本次旅行

### 7.1.2 简化版的明确边界
- ❌ **不**做复杂行程规划（票务、酒店、路线）
- ❌ **不**做实时地图导航
- ❌ **不**做天气/汇率/翻译
- ❌ **不**做社交分享
- ❌ **不**做票务/凭证收纳（V2.0+）
- ❌ **不**做行李清单（V2.0+）

✅ V1.0 重点是 **"知识"** 和 **"记录"** 两件事。

---

## 7.2 用户故事

### US-T-01: 添加旅行目的地
> **作为** 婷婷  
> **当** 我计划去一个城市（比如"下个月去西安"）  
> **我想要** 在旅行模块添加"西安"，看到这座城市的历史背景  
> **以便于** 行前做点功课

**验收**：
- 输入城市名 → 调用 LLM 生成历史背景（约 300-500 字）
- 介绍内容包括：城市沿革、著名历史事件、文化特色
- 保存后可重复查看
- 可添加多个地点/景点到"西安"下

### US-T-02: 添加景点/地点
> **作为** 婷婷  
> **当** 我在西安想去兵马俑  
> **我想要** 添加"兵马俑"到"西安"旅行下，AI 介绍它的历史  
> **以便于** 提前了解

**验收**：
- 在"西安"页添加景点
- LLM 生成该景点的历史背景
- 可标记"必去 / 计划去 / 已去 / 跳过"
- 显示在西安的景点列表

### US-T-03: 记录见闻（地点/物品/美食）
> **作为** 婷婷  
> **当** 我在博物馆看到一件文物  
> **我想要** 拍/输入这件文物的名字/简介，AI 介绍它  
> **以便于** 了解眼前的事物

**验收**：
- 旅行主页有"+记录见闻"按钮
- 见闻类型：地点 / 物品 / 美食
- 输入：标题、照片、我的笔记
- LLM 介绍：基于标题/笔记生成
- 见闻按时间顺序排列
- 关联到具体旅行（城市）

### US-T-04: 记录美食
> **作为** 婷婷  
> **当** 我吃了一碗 biangbiang 面  
> **我想要** 记录"biangbiang 面"并附上照片，AI 介绍它的历史与做法  
> **以便于** 以后回味

**验收**：
- 见闻类型选"美食"
- 必填：名称
- 选填：照片、餐厅、价格、口味评分（1-5）、我的笔记
- LLM 介绍：起源、做法、文化背景

### US-T-05: 时间线回顾
> **作为** 婷婷  
> **当** 旅行结束回到家  
> **我想要** 看本次旅行的时间线（按时间排序的所有见闻）  
> **以便于** 回忆与分享给朋友（口头）

**验收**：
- 时间线视图：日期 → 见闻卡片流
- 见闻卡片显示：照片、标题、类型图标、AI 介绍
- 按旅行分组显示
- 可导出为 PDF / 长图（V2.0+）

### US-T-06: 旅行列表
> **作为** 婷婷  
> **当** 我想查看过往旅行  
> **我想要** 看所有旅行列表（按时间倒序）  
> **以便于** 翻看

**验收**：
- 旅行列表：旅行名称、日期范围、见闻数、城市图
- 点击进入旅行详情
- 新建旅行：填名称、起止日期、目的地城市

---

## 7.3 数据模型

```swift
import Foundation
import SwiftData

// MARK: - 旅行
@Model
final class Trip {
    @Attribute(.unique) var id: UUID
    var name: String              // "西安四日游"
    var startDate: Date
    var endDate: Date?
    var coverImagePath: String?   // 旅行封面图
    var notes: String?            // 总体笔记
    var status: TripStatus        // 计划中 / 进行中 / 已完成
    var createdAt: Date
    var updatedAt: Date

    // 关联
    @Relationship(deleteRule: .cascade, inverse: \City.trip)
    var cities: [City] = []

    @Relationship(deleteRule: .cascade, inverse: \Experience.trip)
    var experiences: [Experience] = []

    init(name: String, startDate: Date) {
        self.id = UUID()
        self.name = name
        self.startDate = startDate
        self.status = .planned
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

enum TripStatus: String, Codable, CaseIterable {
    case planned     // 计划中
    case ongoing     // 进行中
    case completed   // 已完成
}

// MARK: - 城市
@Model
final class City {
    @Attribute(.unique) var id: UUID
    var name: String              // "西安"
    var country: String?          // "中国"
    var historicalBackground: String?   // LLM 生成，缓存
    var backgroundGeneratedAt: Date?
    var visitDate: Date?          // 实际到访日期
    var sortIndex: Int
    var createdAt: Date

    @Relationship var trip: Trip?

    // 关系
    @Relationship(deleteRule: .cascade, inverse: \Place.city)
    var places: [Place] = []

    init(name: String, trip: Trip? = nil) {
        self.id = UUID()
        self.name = name
        self.trip = trip
        self.sortIndex = 0
        self.createdAt = Date()
    }
}

// MARK: - 景点
@Model
final class Place {
    @Attribute(.unique) var id: UUID
    var name: String              // "兵马俑"
    var category: PlaceCategory   // 景点 / 餐厅 / 商店 / 公园 / 博物馆
    var historicalBackground: String?  // LLM 生成
    var backgroundGeneratedAt: Date?
    var address: String?
    var visitStatus: VisitStatus  // 必去 / 计划去 / 已去 / 跳过
    var rating: Int?              // 1-5
    var notes: String?
    var sortIndex: Int
    var createdAt: Date
    var visitedAt: Date?

    @Relationship var city: City?

    init(name: String, category: PlaceCategory, city: City? = nil) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.city = city
        self.visitStatus = .planned
        self.sortIndex = 0
        self.createdAt = Date()
    }
}

enum PlaceCategory: String, Codable, CaseIterable {
    case attraction  // 景点
    case restaurant  // 餐厅
    case museum      // 博物馆
    case park        // 公园
    case shopping    // 商店
    case other

    var displayName: String { ... }
    var iconName: String { ... }
}

enum VisitStatus: String, Codable, CaseIterable {
    case must        // 必去
    case planned     // 计划去
    case visited     // 已去
    case skipped     // 跳过
}

// MARK: - 见闻
@Model
final class Experience {
    @Attribute(.unique) var id: UUID
    var title: String             // "唐三彩骆驼载乐俑"
    var type: ExperienceType      // 地点 / 物品 / 美食 / 事件
    var aiIntroduction: String?   // LLM 生成
    var introductionGeneratedAt: Date?
    var userNotes: String?        // 婷婷的笔记
    var imagePaths: [String]      // 照片路径
    var occurredAt: Date          // 见闻发生时间
    var createdAt: Date

    // 可选关联
    @Relationship var trip: Trip?
    @Relationship var city: City?
    @Relationship var place: Place?     // 关联到某个景点（可选）

    // 美食专属
    var flavorRating: Int?        // 1-5
    var priceRange: String?       // "¥50-100"

    init(title: String, type: ExperienceType, trip: Trip? = nil) {
        self.id = UUID()
        self.title = title
        self.type = type
        self.trip = trip
        self.imagePaths = []
        self.occurredAt = Date()
        self.createdAt = Date()
    }
}

enum ExperienceType: String, Codable, CaseIterable {
    case place       // 地点
    case object      // 物品
    case food        // 美食
    case event       // 事件

    var displayName: String { ... }
    var iconName: String { ... }
}
```

---

## 7.4 LLM 集成

### 7.4.0 功能分级

**本模块 V1.0 中所有 LLM 相关功能均为付费功能（tier = .paid）**，需通过 `FeatureGate` 记录用量。

| 子功能 | 分级 | 触发 Feature 枚举值 | 备注 |
|--------|------|---------------------|------|
| 旅行/城市/景点 CRUD | ✅ 免费 | - | 本地 SwiftData |
| 见闻记录与时间线 | ✅ 免费 | - | 本地 SwiftData |
| 生成城市历史背景 | 💎 付费 | `.llmCityHistory` | LLM API |
| 生成景点历史介绍 | 💎 付费 | `.llmPlaceHistory` | LLM API |
| 生成见闻介绍 | 💎 付费 | `.llmExperienceIntro` | LLM API |
| 旅行统计 | ✅ 免费 | - | 本地计算 |

**用量追踪**：每次 LLM 调用在 `*UseCase.execute()` 中执行 `featureGate.record(.xxx, metadata: [...])`。

**降级策略**：LLM 失败时，用户可手动填写内容；不阻断主流程。

### 7.4.1 Prompt 设计

#### Prompt 1: 城市历史背景
```
你是一名文化向导。{nickname} 即将访问/正在访问"{cityName}"这座城市。
请用中文为她介绍这座城市的历史背景，包括：
- 建城历史
- 重要的历史事件（3-5 个）
- 文化特色
- 现代地位

要求：
- 300-500 字
- 通俗易懂，避免学术化
- 适合旅行场景阅读
- 不要虚构不存在的事件
```

#### Prompt 2: 景点介绍
```
你是一名知识渊博的导游。{nickname} 在"{cityName}"想了解"{placeName}"这个景点。
请用中文介绍它的：
- 历史由来
- 主要看点
- 游览建议（时长、最佳季节等）

要求：
- 200-400 字
- 旅行实用向
- 不确定的内容明确说明
```

#### Prompt 3: 见闻介绍
```
你是一名见多识广的旅行伙伴。{nickname} 在旅行中遇到了下面这件事：

类型：{type}
标题：{title}
她的笔记：{userNotes}

请用中文为这件"她所见所闻"的事做个有趣的介绍：
- 它是什么 / 来历
- 背景知识
- 文化意义（如适用）

要求：
- 150-300 字
- 口语化、亲切
- 美食类可介绍做法/起源
- 物品类（如文物）可介绍朝代/用途
```

### 7.4.2 缓存策略

```swift
// Core/LLM/LLMResponseCache.swift
class LLMResponseCache {
    func cachedResponse(prompt: String) -> String?
    func cacheResponse(prompt: String, response: String)
    func clearExpired()  // 30 天后过期
}
```

- 同一查询 7 天内不重复调用 LLM
- 用户可手动"重新生成"覆盖缓存

### 7.4.3 调用方式

```swift
// Modules/Travel/UseCases/QueryCityHistoryUseCase.swift
class QueryCityHistoryUseCase {
    private let llmClient: LLMClient
    private let cityRepository: CityRepository
    private let cache: LLMResponseCache

    func execute(city: City) async throws -> String {
        // 1. 查缓存
        if let cached = city.historicalBackground,
           let generatedAt = city.backgroundGeneratedAt,
           Date().timeIntervalSince(generatedAt) < 7 * 24 * 3600 {
            return cached
        }

        // 2. 构造 prompt
        let prompt = """
        你是一名文化向导。\(AppConfig.shared.nickname) 即将访问"\(city.name)"这座城市...
        """

        // 3. 调 LLM
        let response = try await llmClient.chat(
            messages: [.user(prompt)],
            options: LLMOptions(temperature: 0.7, maxTokens: 800)
        )

        // 4. 存数据库 + 缓存
        city.historicalBackground = response.content
        city.backgroundGeneratedAt = Date()
        try await cityRepository.save(city)

        return response.content
    }
}
```

---

## 7.5 功能详细设计

### 7.5.1 旅行主页

**视图**：
- 顶部：所有旅行统计（去过 X 个城市，Y 段旅行，Z 条见闻）
- 中部：当前/最近旅行卡片
- 列表：所有旅行（按时间倒序）
- 底部：+ 新建旅行

**当前旅行卡片**（若 status == .ongoing）：
- 大图（第一个城市的图片或用户上传的封面）
- 旅行名称 + 日期
- 进度条
- "添加见闻"快捷按钮

### 7.5.2 新建/编辑旅行

**字段**：
- 旅行名称 *（必填）*
- 目的地城市 *（多选，可后续添加）*
- 起止日期 *（必填）*
- 封面图 *（可选）*
- 总体笔记 *（可选）*
- 状态（计划中/进行中/已完成）

**智能辅助**：
- 输入城市名时，自动联想
- 起止日期可根据历史旅行推荐

### 7.5.3 城市详情

**视图**：
- 顶部：城市名 + 国家 + 旅行归属
- 历史背景卡片（LLM 生成）
- 景点列表（按 visitStatus 分组）
- 见闻列表（按时间倒序）
- 操作：编辑、删除、加入新景点、添加见闻

**操作**：
- "刷新历史背景"：重新调 LLM
- "编辑背景"：手动修改 LLM 输出
- "标记已访问"：设置 visitDate

### 7.5.4 景点管理

**列表视图**：
- 卡片显示：图标、名称、状态标签、评分
- 拖拽排序
- 按状态分组（默认）

**详情**：
- 大图（V2.0+）
- 历史背景
- 我的笔记
- 评分
- 关联的见闻
- 地图位置（V2.0+）

### 7.5.5 见闻记录（核心）

**入口**：
- 旅行页"+ 记录见闻"按钮
- 见闻类型选择：📍 地点 / 🏺 物品 / 🍜 美食 / 🎉 事件

**表单**：
- 类型 *（必选）*
- 标题 *（必填）*
- 照片 *（可多张）*
- 我的笔记 *（可选）*
- 发生时间 *（默认现在，可改）*
- 关联旅行 *（默认当前旅行）*
- 关联城市/景点 *（可选）*

**美食专属**：
- 口味评分（1-5 星）
- 价格区间
- 推荐人/餐厅

**AI 介绍**：
- 自动生成（在标题/笔记填写后）
- 用户可编辑
- 重新生成按钮

### 7.5.6 时间线视图

**视图**：
- 按"旅行 → 日期 → 见闻"层级展开
- 日期作为分组标题
- 见闻卡片：照片、标题、类型图标、简短的 AI 介绍（首段）

**操作**：
- 下拉刷新
- 长按见闻 → 编辑/删除
- 时间线顶部"导出"按钮（V2.0+）

### 7.5.7 旅行统计

- 累计旅行数
- 累计城市数
- 累计见闻数
- 去过最多的国家
- 美食见闻数 Top 5

---

## 7.6 关键流程详解

### 7.6.1 行前：添加城市并生成历史背景

```
[旅行主页] 点击 + 新建旅行
    ↓
[填表单] 名称"西安四日游"、起止日期
    ↓
[添加城市] 选"西安"
    ↓
[后台] QueryCityHistoryUseCase 自动触发
  - LLM 调用（~3-5 秒）
  - 进度指示
    ↓
[城市详情] 出现历史背景卡片
  - 可滚动查看
  - 可编辑
  - 可重新生成
```

### 7.6.2 行中：记录见闻

```
[旅行详情] 点击 + 记录见闻
    ↓
[选类型] 选"物品"
    ↓
[填表单]
  标题：唐三彩骆驼载乐俑
  照片：[拍照 / 选相册]
  笔记：陕西历史博物馆看到的
  时间：现在
    ↓
[保存] 后台
  - 上传图片到本地
  - 存 Experience 对象
  - 触发 GenerateExperienceIntroductionUseCase
    ↓
[AI 介绍出现] 在见闻卡片下方
  "这是唐代的一种精美陶器..."
    ↓
[用户可编辑] AI 介绍
```

### 7.6.3 行中：快速添加美食

```
[主页] 快捷"今天吃了啥"按钮
    ↓
[极简表单]
  名字：[biangbiang 面]
  评分：[⭐⭐⭐⭐]
  [拍照]  [保存]
    ↓
[AI 介绍] "biangbiang 面是陕西传统面食..."
    ↓
[旅行统计] 美食数 +1
```

---

## 7.7 异常场景

| 场景 | 行为 |
|------|------|
| LLM 调用失败 | 提示"暂时无法生成介绍"，用户可手动填写 |
| LLM 生成内容不准确 | 明确标注"以下由 AI 生成"，鼓励用户编辑 |
| 网络断开 | 见闻可正常保存，AI 介绍标记"待生成"，联网后补 |
| 用户填的标题太短/太模糊 | AI 可能生成不准确内容，UI 提示"建议补充详情" |
| 同一城市/景点已存在 | 提示用户是否复用旧数据 |
| 见闻图片过大 | 自动压缩到 1080p |

---

## 7.8 验收清单（V1.0）

- [ ] 用户可创建/编辑/删除旅行
- [ ] 用户可添加城市/景点，AI 生成历史背景
- [ ] 用户可记录见闻（地点/物品/美食/事件）
- [ ] 见闻的 AI 介绍能正常生成
- [ ] 时间线视图正常展示
- [ ] 旅行统计正确
- [ ] 数据本地存储，AI 结果本地缓存
- [ ] 离线状态下，已生成内容可正常浏览
- [ ] 离线状态下，新增见闻可保存，AI 介绍标记为"待生成"

---

## 7.9 与"婷婷的家"模块的差异

| 维度 | 婷婷的家 | 婷婷的旅行 |
|------|---------|------------|
| 主要交互 | 语音 + 手动 | 手动 + LLM 知识 |
| 数据复杂度 | 中（物品、房间、标签） | 高（旅行、城市、景点、见闻） |
| AI 依赖 | 低（V1.0 规则） | 高（核心是 AI 介绍） |
| 离线可用性 | 完全离线 | 部分离线（AI 需联网） |
| 性能要求 | 列表性能 + 语音实时 | LLM 响应速度 |
| 业务复杂度 | 单模块闭环 | 多层级数据 + 跨旅行关联 |

---

> 接下来：[08-远期模块设计](./08-远期模块设计/) 看 V2.0+ 的模块设计。
