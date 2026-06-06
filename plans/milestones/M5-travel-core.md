# M5 · 婷婷的旅行 - 基础（1.5 周）

> **目标**：旅行模块手动模式全跑通（LLM 在 M6）。  
> **依赖**：M2  
> **设计参考**：[docs/07-MVP-婷婷的旅行.md](../../docs/07-MVP-婷婷的旅行.md)

---

## 1. 任务清单

### T5.1 数据模型

**目标**：建立旅行模块的 SwiftData @Model。

**设计参考**：[docs/07 §7.3](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 创建 `Modules/Travel/Models/Trip.swift`
2. 创建 `Modules/Travel/Models/City.swift`
3. 创建 `Modules/Travel/Models/Place.swift`
4. 创建 `Modules/Travel/Models/Experience.swift`
5. 创建枚举：
   - `TripStatus`（planned/ongoing/completed）
   - `PlaceCategory`（attraction/restaurant/museum/park/shopping/other）
   - `VisitStatus`（must/planned/visited/skipped）
   - `ExperienceType`（place/object/food/event）
6. 把 Model 加入 `Schema`
7. 单元测试：基本 CRUD + 关系

**DoD**：
- [ ] 4 个 Model + 4 个枚举就位
- [ ] 关联关系正确（Trip-City, City-Place, Trip-Experience）
- [ ] 单元测试通过

---

### T5.2 Repository 协议 + SwiftData 实现

**目标**：旅行模块 Repository 抽象。

**设计参考**：[docs/05 §5.4.1](../../docs/05-架构设计.md)

**操作步骤**：
1. 创建 4 个 Repository 协议：
   - `TripRepository`
   - `CityRepository`
   - `PlaceRepository`
   - `ExperienceRepository`
2. 在 `Core/Persistence/` 下创建 4 个 SwiftData 实现
3. 在 `App/TingBaoApp.swift` 中实例化
4. 单元测试：覆盖所有方法

**DoD**：
- [ ] 4 个 Repository 协议 + 实现
- [ ] 单元测试通过

---

### T5.3 UseCase

**目标**：业务用例层。

**设计参考**：[docs/07 §7.5](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 创建 `Modules/Travel/UseCases/`：
   - `CreateTripUseCase`
   - `UpdateTripUseCase`
   - `DeleteTripUseCase`
   - `AddCityToTripUseCase`
   - `AddPlaceToCityUseCase`
   - `RecordExperienceUseCase`（美食见闻走此）
   - `QueryTravelStatisticsUseCase`
2. 单元测试：100% 覆盖

**DoD**：
- [ ] 7+ UseCase 就位
- [ ] 单元测试覆盖率 100%

---

### T5.4 UI 实现（手动模式）

**目标**：旅行模块的所有手动交互界面。

**设计参考**：[docs/07 §7.5](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 创建 `Modules/Travel/Views/`：
   - `TravelTabView.swift`：Tab 根视图
   - `TripListView.swift`：旅行列表
   - `TripDetailView.swift`：旅行详情
   - `TripEditView.swift`：新建/编辑旅行
   - `CityDetailView.swift`：城市详情（含历史背景占位，M6 填）
   - `PlaceListView.swift`：景点列表
   - `PlaceEditView.swift`：新建/编辑景点
   - `ExperienceListView.swift`：见闻列表
   - `ExperienceEditView.swift`：新建/编辑见闻（含类型选择）
2. 创建对应 ViewModel
3. 单元测试：ViewModel 业务逻辑

**DoD**：
- [ ] 9 个 View 跑通
- [ ] 旅行-城市-景点-见闻的层级导航流畅
- [ ] 列表 60fps

---

### T5.5 时间线视图

**目标**：见闻按时间排序的瀑布流。

**设计参考**：[docs/07 §7.5.6](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 创建 `Modules/Travel/Views/TimelineView.swift`：
   - 按"旅行 → 日期 → 见闻"层级展开
   - 日期作为分组标题
   - 见闻卡片：照片、标题、类型图标、AI 介绍（占位）
2. 单元测试

**DoD**：
- [ ] 时间线视图渲染正确
- [ ] 滚动 60fps

---

### T5.6 旅行统计页（基础）

**目标**：显示累计旅行/城市/见闻数。

**设计参考**：[docs/07 §7.5.7](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 创建 `Modules/Travel/Views/TravelStatsView.swift`
2. 计算：累计旅行数、累计城市数、累计见闻数
3. 单元测试

**DoD**：
- [ ] 统计页正确显示

---

### T5.7 单元测试 + UI 测试

**目标**：确保模块质量。

**操作步骤**：
1. UseCase 单元测试 100% 覆盖
2. UI 测试：创建旅行 → 加城市 → 加景点 → 加见闻

**DoD**：
- [ ] 单元测试通过
- [ ] UI 测试套件跑通

---

## 2. 验收标准

### 2.1 功能验收

- [ ] 旅行 CRUD：增/改/删/查
- [ ] 城市 CRUD（含 AI 介绍占位字段）
- [ ] 景点 CRUD（含必去/计划/已去/跳过状态）
- [ ] 见闻 CRUD（地点/物品/美食/事件 4 种类型）
- [ ] 时间线视图
- [ ] 旅行统计页
- [ ] 数据可正常持久化

### 2.2 测试验收

- [ ] UseCase 单元测试覆盖率 100%
- [ ] Repository 单元测试覆盖率 ≥ 80%
- [ ] UI 测试套件通过

### 2.3 性能验收

- [ ] 旅行切换无卡顿
- [ ] 时间线滚动 60fps

---

## 3. 风险与回退

| 风险 | 影响 | 回退 |
|------|------|------|
| 多层级关系导致 SwiftData 查询慢 | 大数据量卡顿 | 加索引；M7 优化 |
| 见闻图片存储膨胀 | 设备空间 | 缩略图（M7） |

---

## 4. 交付物

- [ ] 旅行模块可手动使用
- [ ] UseCase 100% 测试
- [ ] 截图：9 个主要 View
- [ ] 真机演示视频

---

> 完成后进入 [M6 · 婷婷的旅行 - LLM](./M6-travel-llm.md)
