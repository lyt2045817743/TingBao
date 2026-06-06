# M6 · 婷婷的旅行 - LLM（1.5 周）

> **目标**：LLM 集成 + 缓存 + 用量追踪。  
> **依赖**：M5  
> **设计参考**：[docs/07 §7.4](../../docs/07-MVP-婷婷的旅行.md)、[docs/09 §9.13](../../docs/09-横切关注点.md)

---

## 1. 任务清单

### T6.1 Prompt 设计

**目标**：3 个 LLM 提示词模板。

**设计参考**：[docs/07 §7.4.1](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 创建 `Core/LLM/Prompts/CityHistoryPrompt.swift`
2. 创建 `Core/LLM/Prompts/PlaceHistoryPrompt.swift`
3. 创建 `Core/LLM/Prompts/ExperienceIntroductionPrompt.swift`
4. 每个 Prompt 包含：
   - 静态系统提示
   - 动态变量：`nickname`、`cityName`、`placeName`、`type`、`title`、`userNotes`
   - 构造方法 + `content: String` 属性
5. 单元测试：模板正确填充

**DoD**：
- [ ] 3 个 Prompt 文件就位
- [ ] 单元测试覆盖变量替换

---

### T6.2 QueryCityHistoryUseCase

**目标**：生成城市历史背景，含缓存 + 用量追踪。

**设计参考**：[docs/07 §7.4.3](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 创建 `Modules/Travel/UseCases/QueryCityHistoryUseCase.swift`：
   - 检查缓存（7 天内）
   - 调 LLM
   - **记账**：`featureGate.record(.llmCityHistory, metadata: [...])`
   - 存数据库
   - 返回内容
2. 单元测试：
   - 缓存命中
   - 缓存过期后调 LLM
   - LLM 失败降级
   - 用量记录正确

**DoD**：
- [ ] UseCase 完整
- [ ] 单元测试覆盖所有分支

---

### T6.3 QueryPlaceHistoryUseCase

**目标**：生成景点历史介绍。

**操作步骤**：
1. 类似 T6.2，使用 `.llmPlaceHistory`
2. 单元测试

**DoD**：
- [ ] UseCase 完整 + 单元测试

---

### T6.4 GenerateExperienceIntroductionUseCase

**目标**：生成见闻 AI 介绍。

**操作步骤**：
1. 类似 T6.2，使用 `.llmExperienceIntro`
2. 单元测试

**DoD**：
- [ ] UseCase 完整 + 单元测试

---

### T6.5 LLM 错误处理

**目标**：优雅处理 LLM 失败/超时/限流。

**设计参考**：[docs/09 §9.13.6](../../docs/09-横切关注点.md)

**操作步骤**：
1. 实现 `LLMClient` 错误处理：
   - 网络超时（3 秒）→ 降级
   - 429 限流 → 等待 + 重试
   - 5xx 服务错误 → 降级到本地缓存
   - 4xx 客户端错误 → 提示用户
2. 单元测试：mock 各错误
3. UI 错误提示

**DoD**：
- [ ] 4 种错误有不同处理
- [ ] UI 友好
- [ ] 单元测试通过

---

### T6.6 AI 介绍 UI 展示

**目标**：AI 生成内容有"由 AI 生成"标注 + 编辑入口。

**设计参考**：[docs/07 §7.5.5](../../docs/07-MVP-婷婷的旅行.md)

**操作步骤**：
1. 修改 `CityDetailView`、`PlaceDetailView`、`ExperienceEditView`
2. AI 介绍卡片顶部添加"✨ 由 AI 生成"标签
3. "编辑"按钮 → 弹出可编辑 TextEditor
4. "重新生成"按钮 → 调 LLM
5. 单元测试

**DoD**：
- [ ] 3 处 UI 集成
- [ ] 编辑/重新生成可用

---

### T6.7 用量统计页

**目标**：把用量接入 Profile Tab。

**设计参考**：[docs/09 §9.13.5](../../docs/09-横切关注点.md)

**操作步骤**：
1. 在 Profile Tab 中添加"用量统计"入口
2. 打开 `UsageStatsView`
3. 显示：本月 LLM 调用总次数、本月预估费用、按 Feature 拆分、按日期趋势
4. 单元测试

**DoD**：
- [ ] Profile Tab 中可访问
- [ ] 数据正确显示

---

### T6.8 设置页（LLM 配置）

**目标**：用户在设置中配置 LLM Provider 和 API Key。

**设计参考**：[docs/09 §9.11](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Modules/Profile/Views/LLMConfigView.swift`
2. 选择 Provider（V1.0 仅 MiniMax M3）
3. 输入 API Key（存 Keychain）
4. 单元测试：Provider 切换

**DoD**：
- [ ] 设置页可配
- [ ] API Key 加密存储

---

### T6.9 软上限提示

**目标**：超软上限时友好提示。

**设计参考**：[docs/09 §9.13.6](../../docs/09-横切关注点.md)

**操作步骤**：
1. UseCase 调用前检查 `featureGate.shouldWarn(.xxxFeature)`
2. 超限显示 Toast："今日用量较多，是否继续？"
3. 用户选择继续才调 LLM
4. 单元测试

**DoD**：
- [ ] 软上限检查生效
- [ ] UI 提示友好

---

### T6.10 UI 测试 + 真机测试

**目标**：验证完整 LLM 流程。

**操作步骤**：
1. UI 测试：
   - 添加城市 → 等待 AI 介绍出现
   - 添加景点 → 等待介绍出现
   - 添加见闻 → 等待介绍出现
   - 打开用量统计 → 验证数据
2. 真机测试：
   - 真实 API Key 接入
   - 5 个不同城市测试介绍质量
   - 记录失败案例

**DoD**：
- [ ] UI 测试通过
- [ ] 真机测试报告

---

## 2. 验收标准

### 2.1 功能验收

- [ ] 添加城市自动生成 300-500 字历史背景
- [ ] 添加景点自动生成 200-400 字介绍
- [ ] 添加见闻自动生成 150-300 字介绍
- [ ] 7 天内同 query 不重复调用
- [ ] "由 AI 生成"标签显示
- [ ] 编辑/重新生成可用
- [ ] 用量统计正确
- [ ] 软上限提示

### 2.2 测试验收

- [ ] 3 个 LLM UseCase 单元测试覆盖率 100%
- [ ] 缓存命中/失效测试
- [ ] 错误处理测试（4 种错误）
- [ ] UI 测试覆盖主流程
- [ ] 真机演示

### 2.3 性能验收

- [ ] LLM 首字响应 < 3 秒
- [ ] 缓存命中 < 100ms
- [ ] 用量统计页加载 < 1 秒

---

## 3. 风险与回退

| 风险 | 影响 | 回退 |
|------|------|------|
| MiniMax M3 API Key 失效 | M6 卡住 | 切换 OpenAI Provider |
| LLM 生成内容质量差 | 用户体验差 | 编辑入口已留；改进 Prompt |
| 用量超月度套餐 | 财务压力 | 软上限 + 缓存 |
| LLM 失败频繁 | 模块不可用 | 降级到手动填写 |

---

## 4. 交付物

- [ ] LLM 全流程跑通
- [ ] 3 个 UseCase 完整 + 测试
- [ ] 用量统计页
- [ ] 设置页 LLM 配置
- [ ] 真机演示视频
- [ ] LLM 质量评估报告

---

> 完成后进入 [M7 · 集成与发布准备](./M7-integration.md)
