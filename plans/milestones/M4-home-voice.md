# M4 · 婷婷的家 - 语音（1.5 周）

> **目标**：把语音输入和后处理集成到家模块。  
> **依赖**：M3  
> **设计参考**：[docs/06 §6.4.1](../../docs/06-MVP-婷婷的家.md)、[docs/09 §9.14](../../docs/09-横切关注点.md)

---

## 1. 任务清单

### T4.1 VoiceInputButton 通用组件

**目标**：可嵌入任意 View 的语音按钮。

**设计参考**：[docs/09 §9.1](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Core/Speech/VoiceInputButton.swift`：
   - SwiftUI 组件
   - 点击开始/结束录音
   - 显示录音状态（idle/recording/processing）
   - 回调：`onResult: (String) -> Void`
2. 在 Demo View 中测试
3. 单元测试：状态机

**DoD**：
- [ ] 按钮可在不同 View 中嵌入
- [ ] 状态切换正确
- [ ] 单元测试覆盖状态机

---

### T4.2 VoiceInputCoordinator

**目标**：语音流程编排。

**设计参考**：[docs/06 §6.4.1 流程图](../../docs/06-MVP-婷婷的家.md)

**操作步骤**：
1. 创建 `Core/Speech/VoiceInputCoordinator.swift`：
   - 权限检查
   - 调用 SpeechRecognizer
   - 调用 SpeechPostProcessor
   - 返回处理结果
2. 单元测试：mock 各个组件

**DoD**：
- [ ] Coordinator 协调完整流程
- [ ] 单元测试通过

---

### T4.3 ItemLocationParser

**目标**：把口语化文本解析为「物品 + 位置」。

**设计参考**：[docs/06 §6.4.1 NLP 解析规则](../../docs/06-MVP-婷婷的家.md)

**操作步骤**：
1. 创建 `Modules/Home/Services/ItemLocationParser.swift`：
   ```swift
   struct ParsedItemLocation {
       var itemName: String
       var locationDescription: String
       var roomHint: String?
   }

   class ItemLocationParser {
       func parse(_ text: String, knownRooms: [Room]) -> ParsedItemLocation? { ... }
   }
   ```
2. 实现规则：
   - "X 在 Y" → 物品=X, 位置=Y
   - "X 放/收 在 Y" → 同上
   - "X Y"（无动词）→ 智能拆分
   - 房间匹配：在位置描述中找 knownRooms 的 name
3. 单元测试：20+ 测试用例

**DoD**：
- [ ] 解析器就位
- [ ] 20+ 单元测试通过
- [ ] 准确率 ≥ 80%（在测试集上）

---

### T4.4 集成 RecordItemLocationUseCase

**目标**：把语音流程接入家模块的 UseCase。

**操作步骤**：
1. 实现 `RecordItemLocationUseCase.execute(item: Item)`（M3 已建框架）
2. ViewModel 在语音确认卡片"保存"时调用
3. 单元测试

**DoD**：
- [ ] UseCase 实现完整
- [ ] ViewModel 集成

---

### T4.5 集成 AddShoppingItemUseCase

**目标**：语音加购物清单。

**操作步骤**：
1. 实现 `AddShoppingItemUseCase.execute(item: ShoppingItem)`
2. NLP 解析：识别"X 用完了/没了/缺"等关键词 → 加购物清单
3. ViewModel 集成

**DoD**：
- [ ] 购物清单语音流程跑通

---

### T4.6 语音确认卡片 UI

**目标**：弹出的确认卡片含"已简化"标签 + 查看原文。

**设计参考**：[docs/06 §6.4.1.1](../../docs/06-MVP-婷婷的家.md)、[docs/09 §9.14.6](../../docs/09-横切关注点.md)

**操作步骤**：
1. 创建 `Modules/Home/Views/VoiceConfirmCard.swift`：
   - 显示已简化文本
   - 顶部标签："🟢已简化" / "⚪原始"
   - 切换按钮："查看原文"
   - 字段编辑：物品名、房间、位置
   - 取消 / 保存按钮
2. 单元测试

**DoD**：
- [ ] 卡片 UI 完整
- [ ] 切换"原始/简化"功能正常

---

### T4.7 权限申请引导

**目标**：首次使用语音时引导用户授权。

**操作步骤**：
1. 检查麦克风权限
2. 检查语音识别权限
3. 未授权时显示引导页（带"去设置"按钮）
4. 拒绝后再次尝试：友好提示

**DoD**：
- [ ] 首次使用正确引导
- [ ] 拒绝后再次尝试不卡死

---

### T4.8 异常处理

**目标**：覆盖所有异常情况。

**设计参考**：[docs/06 §6.4.1 异常处理表](../../docs/06-MVP-婷婷的家.md)

**操作步骤**：
1. 处理：
   - 无权限 → 引导设置
   - 识别为空 → Toast "没听清"
   - 识别有歧义 → 让用户选
   - 网络问题 → 切 on-device
   - 简化失败 → 显示原文
2. 单元测试：每种异常

**DoD**：
- [ ] 5 种异常都有处理
- [ ] UI 友好，无崩溃

---

### T4.9 UI 测试（语音流程，mock）

**目标**：自动化测试语音主流程。

**操作步骤**：
1. 创建 `Tests/TingBaoUITests/HomeVoiceUITests.swift`
2. 编写测试：
   - 点击语音按钮
   - mock 返回"电烙铁在书房抽屉"
   - 验证弹出确认卡片
   - 验证字段填充正确
   - 点击保存
   - 验证物品出现在列表
3. 集成到 CI

**DoD**：
- [ ] UI 测试通过
- [ ] 集成到 CI

---

### T4.10 真机测试

**目标**：在真机上验证语音准确度。

**操作步骤**：
1. 准备测试语料：10 条典型句子
2. 安静环境下录 10 次
3. 统计成功率（成功 = 解析正确）
4. 失败案例记录，调整 NLP 规则

**DoD**：
- [ ] 真机测试 10 次成功 ≥ 8 次
- [ ] 失败案例已记录

---

## 2. 验收标准

### 2.1 功能验收

- [ ] 语音记物品：10 次成功 ≥ 8 次
- [ ] 语音加购物清单：5 次成功 ≥ 4 次
- [ ] 口语化自动简化（用户编辑率 < 30%）
- [ ] 异常情况有友好提示
- [ ] 权限申请引导流畅

### 2.2 测试验收

- [ ] NLP 解析器 ≥ 80% 准确率（测试集）
- [ ] UI 测试覆盖语音主流程
- [ ] 真机演示通过

### 2.3 性能验收

- [ ] 语音转写首字 < 1 秒
- [ ] 语音后处理 < 10ms
- [ ] 整体语音流程 < 5 秒

---

## 3. 风险与回退

| 风险 | 影响 | 回退 |
|------|------|------|
| SFSpeechRecognizer 准确度差 | 核心体验差 | V1.0 接受；V2.0 切 Whisper |
| 噪音环境识别率 < 50% | 核心体验差 | 引导用户在安静环境使用 |
| 后处理把"那个"作为强调去掉了 | 改变原意 | 优化规则；M4.10 测试中调整 |

---

## 4. 交付物

- [ ] 语音全流程跑通
- [ ] NLP 解析器 20+ 单元测试
- [ ] 真机演示视频
- [ ] 用户测试报告

---

> 完成后进入 [M5 · 婷婷的旅行 - 基础](./M5-travel-core.md)
