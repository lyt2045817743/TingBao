# M3 · 婷婷的家 - 基础（2 周）

> **目标**：家模块手动模式全跑通（语音在 M4）。  
> **依赖**：M2  
> **设计参考**：[docs/06-MVP-婷婷的家.md](../../docs/06-MVP-婷婷的家.md)

---

## 1. 任务清单

### T3.1 数据模型

**目标**：建立家模块的 SwiftData @Model。

**设计参考**：[docs/06 §6.3](../../docs/06-MVP-婷婷的家.md)

**操作步骤**：
1. 创建 `Modules/Home/Models/Room.swift`：
   ```swift
   @Model final class Room {
       @Attribute(.unique) var id: UUID
       var name: String
       var iconName: String
       var colorHex: String
       var sortIndex: Int
       var createdAt: Date
       var updatedAt: Date
       @Relationship(deleteRule: .cascade, inverse: \Item.room) var items: [Item] = []
   }
   ```
2. 创建 `Modules/Home/Models/Item.swift`：
   ```swift
   @Model final class Item {
       @Attribute(.unique) var id: UUID
       var name: String
       var locationDescription: String
       var notes: String?
       var imagePath: String?
       var quantity: Int
       var lowStockThreshold: Int?
       var createdAt: Date
       var updatedAt: Date
       var lastUsedAt: Date?
       @Relationship var room: Room?
       @Relationship var tags: [Tag] = []
   }
   ```
3. 创建 `Modules/Home/Models/Tag.swift`
4. 创建 `Modules/Home/Models/ShoppingItem.swift`
5. 把这些 Model 加入 `App/TingBaoApp.swift` 的 `Schema`
6. 单元测试：基本 CRUD

**DoD**：
- [ ] 4 个 Model 文件就位
- [ ] 关联关系正确
- [ ] App 启动时 ModelContainer 创建成功

---

### T3.2 Repository 协议 + SwiftData 实现

**目标**：Repository 抽象层。

**设计参考**：[docs/05 §5.4.1](../../docs/05-架构设计.md)

**操作步骤**：
1. 创建 `Modules/Home/Repositories/ItemRepository.swift`：
   ```swift
   protocol ItemRepository {
       func allItems() async throws -> [Item]
       func item(id: UUID) async throws -> Item?
       func items(in room: Room) async throws -> [Item]
       func searchItems(query: String) async throws -> [Item]
       func save(_ item: Item) async throws
       func delete(_ item: Item) async throws
   }
   ```
2. 类似创建 `RoomRepository`、`TagRepository`、`ShoppingItemRepository`
3. 在 `Core/Persistence/` 下创建对应 SwiftData 实现：
   - `SwiftDataItemRepository.swift`
   - `SwiftDataRoomRepository.swift`
   - `SwiftDataTagRepository.swift`
   - `SwiftDataShoppingItemRepository.swift`
4. 在 `App/TingBaoApp.swift` 中实例化并注入
5. 单元测试：用 in-memory container 测试

**DoD**：
- [ ] 4 个 Repository 协议 + 实现
- [ ] 可在 ViewModel 中通过协议调用
- [ ] 单元测试覆盖所有方法

---

### T3.3 UseCase

**目标**：业务用例层。

**设计参考**：[docs/06 §6.5](../../docs/06-MVP-婷婷的家.md)

**操作步骤**：
1. 创建 `Modules/Home/UseCases/RecordItemLocationUseCase.swift`（M4 用，M3 先建好）
2. 创建 `Modules/Home/UseCases/FindItemUseCase.swift`
3. 创建 `Modules/Home/UseCases/AddShoppingItemUseCase.swift`
4. 创建 `Modules/Home/UseCases/UpdateItemUseCase.swift`
5. 创建 `Modules/Home/UseCases/DeleteItemUseCase.swift`
6. 创建 `Modules/Home/UseCases/RoomUseCases.swift`（CRUD）
7. 单元测试：100% 覆盖

**DoD**：
- [ ] 6+ UseCase 就位
- [ ] 每个 UseCase 有单元测试
- [ ] UseCase 依赖通过构造函数注入（便于测试）

---

### T3.4 UI 实现（手动模式）

**目标**：所有手动交互界面。

**设计参考**：[docs/06 §6.4](../../docs/06-MVP-婷婷的家.md)

**操作步骤**：
1. 创建 `Modules/Home/Views/HomeTabView.swift`：Tab 根视图
2. 创建 `Modules/Home/Views/ItemListView.swift`：
   - 网格模式（默认）+ 列表模式切换
   - 搜索栏
   - 筛选（房间、标签）
   - 排序
3. 创建 `Modules/Home/Views/ItemDetailView.swift`
4. 创建 `Modules/Home/Views/ItemEditView.swift`：所有字段填写
5. 创建 `Modules/Home/Views/RoomListView.swift`：房间管理
6. 创建 `Modules/Home/Views/ShoppingListView.swift`：购物清单
7. 创建对应的 `ViewModel`（@Observable）
8. 单元测试：ViewModel 业务逻辑

**DoD**：
- [ ] 6 个 View 跑通
- [ ] 网格 + 列表切换
- [ ] 搜索 200ms debounce
- [ ] 滚动 60fps

---

### T3.5 启动时自动初始化默认房间

**目标**：首次启动时创建默认房间（客厅/卧室/厨房/书房/卫生间）。

**设计参考**：[docs/09 §9.12](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Modules/Home/Services/DefaultRoomInitializer.swift`
2. 在 App 启动后检查：若 `Room.all().isEmpty`，创建默认房间
3. 单元测试：幂等性（多次调用不会重复创建）

**DoD**：
- [ ] 首次启动自动创建 6 个默认房间
- [ ] 二次启动不会重复创建

---

### T3.6 单元测试（UseCase 100%）

**目标**：确保 UseCase 业务逻辑正确。

**操作步骤**：
1. 为每个 UseCase 写至少 3 个测试用例（正常、边界、异常）
2. 整体覆盖率 UseCase 100%

**DoD**：
- [ ] 单元测试通过
- [ ] UseCase 覆盖率 100%

---

### T3.7 UI 测试（关键流程）

**目标**：自动化测试主流程。

**设计参考**：[docs/11 §11.4](../../docs/11-部署与发布.md)

**操作步骤**：
1. 创建 `Tests/TingBaoUITests/HomeTabUITests.swift`
2. 编写测试：
   - 进入 Home Tab
   - 新建房间
   - 新建物品
   - 编辑物品
   - 搜索物品
   - 加购物清单
3. 集成到 CI

**DoD**：
- [ ] 1 个 UI 测试套件跑通
- [ ] 集成到 CI

---

## 2. 验收标准

### 2.1 功能验收

- [ ] 房间 CRUD：增/改/删/查/排序
- [ ] 物品 CRUD：增/改/删/查
- [ ] 物品图片：拍照 / 选相册 / 显示
- [ ] 物品搜索：按名称/位置/标签（200ms debounce）
- [ ] 物品筛选：按房间/标签
- [ ] 购物清单：增/勾选/删
- [ ] 列表 60fps（1000 条数据）
- [ ] 启动后自动初始化默认房间

### 2.2 测试验收

- [ ] UseCase 单元测试覆盖率 100%
- [ ] Repository 单元测试覆盖率 ≥ 80%
- [ ] UI 测试套件通过

### 2.3 性能验收

- [ ] 启动时间 < 2 秒
- [ ] 列表滚动 60fps

---

## 3. 风险与回退

| 风险 | 影响 | 回退 |
|------|------|------|
| SwiftData 关系查询性能 | 大数据量卡顿 | 加索引；M7 评估 |
| 图片存储膨胀 | 设备空间 | 缩略图 + 压缩（M7 处理） |
| 网格布局自适应 | UI 难看 | 多种屏幕尺寸测试 |

---

## 4. 交付物

- [ ] 家模块可手动使用
- [ ] UseCase 100% 测试
- [ ] 截图：6 个主要 View
- [ ] 真机演示视频

---

> 完成后进入 [M4 · 婷婷的家 - 语音](./M4-home-voice.md)
