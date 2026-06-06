# M2 · 通用基础设施（1.5 周）

> **目标**：把 Core 层的关键基础设施全部跑通，为业务模块铺路。  
> **依赖**：M1  
> **设计参考**：[docs/05-架构设计 §5.4](../../docs/05-架构设计.md)、[docs/09-横切关注点](../../docs/09-横切关注点.md)

---

## 1. 任务清单

### T2.1 DesignSystem

**目标**：建立颜色、字体、间距、基础组件。

**设计参考**：[docs/09-横切关注点 §9.6](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Core/DesignSystem/Colors.swift`：定义 `tbPrimary`、`tbSecondary` 等
2. 创建 `Core/DesignSystem/Fonts.swift`：定义 `tbTitle`、`tbBody` 等
3. 创建 `Core/DesignSystem/Spacing.swift`：定义 `TBSpacing.xs/sm/md/lg/xl`
4. 创建 `Core/DesignSystem/Components/`：
   - `TBButton.swift`（primary/secondary/tertiary）
   - `TBCard.swift`
   - `TBTextField.swift`
   - `TBTag.swift`
   - `TBEmptyState.swift`
   - `TBToast.swift`
   - `TBRating.swift`（V1.0 不强求）
5. 在 `Resources/Assets.xcassets` 中添加颜色：
   - `TingBaoPrimary`（暖橙 #FF8C42）
   - `TingBaoSecondary`（米白 #FAF6F0）
   - `TingBaoAccent`（淡蓝 #5B9BD5）
   - `TingBaoText`（深灰 #2C2C2C）
   - `TingBaoSubtle`（浅灰 #999999）
6. 单元测试：组件渲染（用 ViewInspector 或 SnapshotTesting）

**DoD**：
- [ ] 颜色、字体、间距常量可在代码中引用
- [ ] 基础组件可被业务模块使用
- [ ] 单元测试覆盖 5+ 核心组件

---

### T2.2 Configuration（AppConfig + AppNickname + AppText）

**目标**：建立全局配置抽象，支持"婷婷"命名未来可替换。

**设计参考**：[docs/05-架构设计 §5.4.3](../../docs/05-架构设计.md)

**操作步骤**：
1. 创建 `Core/Configuration/AppConfig.swift`：
   ```swift
   struct AppConfig {
       var nickname: String
       var theme: ThemeConfig
       var llmProviderName: String
       // ...
       static let shared = AppConfig(...)
   }
   ```
2. 创建 `Core/Configuration/AppText.swift`：枚举所有用户可见文案
3. 单元测试：验证 `AppText.welcomeMessage` 包含 `AppConfig.shared.nickname`

**DoD**：
- [ ] 全局可访问 `AppConfig.shared`
- [ ] 修改 `AppConfig.shared.nickname` 后 UI 反映
- [ ] 单元测试通过

---

### T2.3 Persistence（SwiftData + Repository 基类）

**目标**：建立 SwiftData 基础设施和 Repository 抽象。

**设计参考**：[docs/05-架构设计 §5.4.1](../../docs/05-架构设计.md)、[docs/10-数据模型总览](../../docs/10-数据模型总览.md)

**操作步骤**：
1. 在 `App/TingBaoApp.swift` 配置 `ModelContainer`：
   ```swift
   let schema = Schema([Item.self, Room.self, Tag.self, ShoppingItem.self, /* ... */])
   let config = ModelConfiguration("TingBao", schema: schema)
   let container = try ModelContainer(for: schema, configurations: config)
   ```
2. 创建 `Core/Persistence/Repository.swift`：通用 Repository 协议（CRUD + 查询）
3. 创建 `Core/Persistence/SwiftDataRepositoryBase.swift`：基础实现类
4. 单元测试：用 `ModelContainer` in-memory 实例测试

**DoD**：
- [ ] `ModelContainer` 在 App 启动时建立
- [ ] 基础 Repository 协议可被业务模块实现
- [ ] 单元测试覆盖 CRUD

---

### T2.4 LLM（Provider 协议 + MiniMax M3 实现 + LLMClient）

**目标**：可插拔 LLM 架构，默认接 MiniMax M3。

**设计参考**：[docs/03-技术调研 §3.4](../../docs/03-技术调研.md)、[docs/05-架构设计 §5.4.2](../../docs/05-架构设计.md)

**操作步骤**：
1. 创建 `Core/LLM/LLMProvider.swift`：协议
   ```swift
   protocol LLMProvider {
       var name: String { get }
       func chat(messages: [LLMMessage], options: LLMOptions) async throws -> LLMResponse
       func stream(messages: [LLMMessage], options: LLMOptions) -> AsyncThrowingStream<String, Error>
   }
   ```
2. 创建 `Core/LLM/LLMMessage.swift`、`LLMOptions.swift`、`LLMResponse.swift`
3. 创建 `Core/LLM/MiniMaxProvider.swift`：调用 MiniMax M3 API
4. 创建 `Core/LLM/LLMClient.swift`：客户端（可切换 Provider）
5. 创建 `Core/LLM/Prompts/`：提示词模板（V1.0 空，M6 填）
6. 单元测试：
   - Mock LLM Provider
   - 测试 LLMClient 切换
   - 测试错误处理

**DoD**：
- [ ] LLMProvider 协议定义清晰
- [ ] MiniMaxProvider 可调用真实 API（在 mock 模式下）
- [ ] LLMClient 可切换 Provider
- [ ] 单元测试覆盖关键路径

---

### T2.5 Speech（SFSpeechRecognizer 封装 + 流式识别）

**目标**：可复用的语音识别服务。

**设计参考**：[docs/03-技术调研 §3.3](../../docs/03-技术调研.md)

**操作步骤**：
1. 创建 `Core/Speech/SpeechRecognizer.swift`：
   - `requestAuthorization() async -> Bool`
   - `transcribe(audioURL: URL) async throws -> String`
   - `startLiveTranscription() -> AsyncStream<String>`
2. 创建 `Core/Speech/SpeechPermission.swift`：权限状态封装
3. 单元测试：
   - 用预录音频文件测试转写
   - 测试权限请求流程
   - 测试空音频 / 错误情况

**DoD**：
- [ ] 在 Demo Tab 中可调用并显示转写结果
- [ ] 单元测试通过（用预录音频）

---

### T2.6 Speech（PostProcessor 协议 + 规则实现）

**目标**：语音转写后处理（口语化精简）。

**设计参考**：[docs/03-技术调研 §3.3.4](../../docs/03-技术调研.md)、[docs/05-架构设计 §5.4.4](../../docs/05-架构设计.md)、[docs/09-横切关注点 §9.14](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Core/Speech/SpeechPostProcessor.swift`：协议
2. 创建 `Core/Speech/RuleBasedSpeechPostProcessor.swift`：V1.0 实现
3. 创建 `Core/Speech/SpeechPostProcessorConfig.swift`：词库配置
4. 单元测试：
   - "电烙铁呃……在书房的、那个、第二个抽屉" → "电烙铁在书房的第二个抽屉。"
   - "嗯嗯那个 苹果" → "苹果"
   - "那那那是的" → "那是"
   - 空字符串、纯语气词、纯重复

**DoD**：
- [ ] 协议定义清晰
- [ ] 规则实现覆盖常见语气词 + 连续重复
- [ ] 10+ 单元测试用例通过
- [ ] 延迟 < 10ms（基准测试）

---

### T2.7 FeatureGate（Feature 枚举 + FeatureGate 服务 + UI）

**目标**：功能分级与用量追踪基础设施。

**设计参考**：[docs/05-架构设计 §5.4.5](../../docs/05-架构设计.md)、[docs/09-横切关注点 §9.13](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Core/FeatureGate/Feature.swift`：
   - `Feature` 枚举（含 V1.0 用到的 3 个 LLM Feature）
   - `FeatureTier` 枚举（free/paid）
   - `FeatureCategory` 枚举
2. 创建 `Core/FeatureGate/UsageStat.swift`：用量统计模型
3. 创建 `Core/FeatureGate/FeatureGate.swift`：
   - `@Observable` 单例 `FeatureGate.shared`
   - `record(_ feature: Feature, metadata: [String: String])`
   - `monthlyUsage() -> [Feature: UsageStat]`
   - `monthlyEstimatedCost() -> Decimal`
   - `shouldWarn(_ feature: Feature) -> Bool`
4. 创建 `Core/FeatureGate/UsageStorage.swift`：SwiftData 持久化
5. 创建 `Core/FeatureGate/FeatureBadge.swift`：SwiftUI 组件
6. 创建 `Core/FeatureGate/UsageStatsView.swift`：用量统计页
7. 在 App 的 `Profile` Tab 中添加"用量统计"入口
8. 单元测试：
   - 记录/读取
   - 软上限判断
   - 月度统计重置

**DoD**：
- [ ] Feature 枚举包含 V1.0 所有付费功能
- [ ] FeatureGate 可记录/读取用量
- [ ] FeatureBadge 正确显示 ✨
- [ ] UsageStatsView 可在 Profile Tab 中打开
- [ ] 单元测试覆盖核心逻辑

---

### T2.8 Notification（本地通知封装）

**目标**：本地通知能力。

**设计参考**：[docs/09-横切关注点 §9.3](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Core/Notification/NotificationService.swift`：
   - `requestPermission() async -> Bool`
   - `schedule(_ notification: LocalNotification)`
   - `cancel(identifier: String)`
2. 单元测试：mock 调度

**DoD**：
- [ ] 协议定义清晰
- [ ] 单元测试通过

---

### T2.9 Logging（os.log 封装）

**目标**：统一日志入口。

**操作步骤**：
1. 创建 `Core/Logging/Logger+Extensions.swift`：
   ```swift
   extension Logger {
       static let app = Logger(subsystem: "com.tingbao.app", category: "App")
       static let persistence = Logger(subsystem: "com.tingbao.app", category: "Persistence")
       static let llm = Logger(subsystem: "com.tingbao.app", category: "LLM")
       static let speech = Logger(subsystem: "com.tingbao.app", category: "Speech")
       static let home = Logger(subsystem: "com.tingbao.app", category: "Home")
       static let travel = Logger(subsystem: "com.tingbao.app", category: "Travel")
   }
   ```

**DoD**：
- [ ] 可在代码中 `Logger.home.info("...")` 调用

---

### T2.10 测试基础设施

**目标**：建立 Mock helpers，简化后续测试。

**操作步骤**：
1. 创建 `Tests/TingBaoTests/Mocks/`：
   - `MockItemRepository.swift`
   - `MockLLMProvider.swift`
   - `MockSpeechRecognizer.swift`
   - `MockFeatureGate.swift`
2. 创建 `Tests/TingBaoTests/Helpers/`：
   - `TestModelContainer.swift`（in-memory）
   - `TestViewModel.swift`（基础）

**DoD**：
- [ ] Mocks 可被业务模块测试引用
- [ ] TestModelContainer 可在测试中创建独立数据库

---

## 2. 验收标准

### 2.1 功能验收

- [ ] 10 个 Core 组件全部就位
- [ ] 在 Profile Tab 中可见"用量统计"入口
- [ ] 5 个 Tab 仍可切换（Profile Tab 现在多了入口）

### 2.2 测试验收

- [ ] 每个 Core 组件有单元测试
- [ ] 整体测试覆盖率 ≥ 60%
- [ ] CI 全绿

### 2.3 工程验收

- [ ] 零第三方依赖（V1.0 目标）
- [ ] 所有协议可被业务模块实现

---

## 3. 风险与回退

| 风险 | 影响 | 回退 |
|------|------|------|
| SwiftData API 与文档差异 | 数据层卡住 | 查阅最新 Apple 文档；必要时回 Core Data |
| SFSpeechRecognizer 测试困难 | 单元测试不足 | 用预录音频 + 真机测试兜底 |
| LLM Provider 文档不全 | 实现卡住 | 调通 curl → 翻译为 Swift 代码 |

---

## 4. 交付物

- [ ] Core 层 10 个组件就位
- [ ] 单元测试覆盖率 ≥ 60%
- [ ] Demo Tab（"我的"）显示用量统计入口
- [ ] 截图：用量统计页（空状态）

---

> 完成后进入 [M3 · 婷婷的家 - 基础](./M3-home-core.md)
