# M1 · 项目脚手架（1 周）

> **目标**：从零搭建一个可编译、可运行、有清晰目录结构的 SwiftUI App。  
> **依赖**：无  
> **设计参考**：[docs/05-架构设计.md §5.3](../../docs/05-架构设计.md)

---

## 1. 任务清单

### T1.1 创建 Xcode 项目

**目标**：在 Xcode 中创建新项目并配置好基础信息。

**操作步骤**：
1. Xcode → File → New → Project → iOS → App
2. Product Name: `TingBao`
3. Interface: SwiftUI
4. Language: Swift
5. Storage: None（SwiftData 后续单独加）
6. Bundle Identifier: `com.tingbao.app`
7. Deployment Target: iOS 17.0
8. 创建路径：`TingBao/App/`

**DoD**：
- [ ] 项目可在 Xcode 打开
- [ ] 模拟器可运行（看到默认 "Hello World"）

---

### T1.2 配置目录结构

**目标**：按 [05-架构设计 §5.3](../../docs/05-架构设计.md) 创建空目录。

**操作步骤**：
1. 在项目根目录创建以下目录：
   ```
   App/
   Core/
     DesignSystem/ Persistence/ LLM/ Speech/ Configuration/
     Notification/ Logging/ Routing/ FeatureGate/ Utilities/
   Modules/
     Home/ Travel/
       Models/ Views/ ViewModels/ UseCases/ Repositories/ Resources/
   Resources/
     Assets.xcassets
   Tests/
     TingBaoTests/ TingBaoUITests/
   Tools/
   docs/  （已存在）
   plans/ （已存在）
   ```
2. 在 Xcode 中创建对应的 Group（与目录对应）
3. 在 `App/` 下保留默认的 `TingBaoApp.swift` 和 `ContentView.swift`

**DoD**：
- [ ] 所有目录存在且在 Xcode 中可见
- [ ] 没有遗留的空文件

---

### T1.3 配置 Info.plist 与 Capabilities

**目标**：为后续模块预留权限配置。

**操作步骤**：
1. Info.plist 添加：
   - `NSSpeechRecognitionUsageDescription`：「用于识别您的语音以快速记录物品位置」
   - `NSMicrophoneUsageDescription`：「用于录制您的语音输入」
   - `NSCameraUsageDescription`：「用于给物品拍照存档」
   - `NSPhotoLibraryUsageDescription`：「用于从相册选择物品照片」
   - `NSPhotoLibraryAddUsageDescription`：「用于保存照片到相册」（V2.0+）
2. 配置 Deployment Target = iOS 17.0
3. 关闭不必要的 Capabilities（如 Sign In with Apple、Push Notifications）
4. 配置 `Display Name`：婷婷的锦囊

**DoD**：
- [ ] Info.plist 包含所有上述 key
- [ ] App 启动后看到显示名为"婷婷的锦囊"

---

### T1.4 配置 Git + .gitignore

**目标**：建立 Git 仓库和忽略规则。

**操作步骤**：
1. 初始化 Git：`git init`
2. 编写 `.gitignore`（参考 [docs/11-部署与发布 §11.3](../../docs/11-部署与发布.md)）：
   ```
   # Xcode
   *.xcodeproj/*
   !*.xcodeproj/project.pbxproj
   *.xcworkspace/*
   DerivedData/
   build/
   *.xcuserstate
   xcuserdata/
   
   # Swift
   .swiftpm/
   .build/
   Package.resolved
   
   # macOS
   .DS_Store
   
   # IDE
   .vscode/
   .idea/
   ```
3. 首次提交：`git add . && git commit -m "chore: initial project scaffolding"`
4. 在 GitHub 创建私有仓库并 push

**DoD**：
- [ ] `.gitignore` 覆盖常见忽略项
- [ ] 远程仓库已创建
- [ ] 首次提交已推送

---

### T1.5 配置 CI

**目标**：PR 触发时自动编译 + 跑单元测试。

**操作步骤**：
1. 在 GitHub 创建 `.github/workflows/ci.yml`
2. Workflow 内容（参考 [docs/11-部署与发布 §11.5](../../docs/11-部署与发布.md)）：
   - 触发：push 到 main/develop、PR
   - 步骤：checkout → setup Xcode 15 → xcodebuild test
3. 提交并验证：开一个空 PR 触发

**DoD**：
- [ ] CI workflow 文件存在
- [ ] PR 触发 CI 且成功

---

### T1.6 创建空 App 入口 + 占位 TabView

**目标**：建立 5 个 Tab 占位，为后续模块铺路。

**操作步骤**：
1. 修改 `App/TingBaoApp.swift`：
   - `@main struct TingBaoApp: App`
   - 注入 `ModelContainer`（空）
2. 创建 `App/RootView.swift`：
   - `TabView` 包含 5 个 Tab：
     - Tab 1：家（`HomeTabView` 占位）
     - Tab 2：旅行（`TravelTabView` 占位）
     - Tab 3：+（暂留空）
     - Tab 4：灵感（占位，V2.0+）
     - Tab 5：我的（`ProfileTabView` 占位）
3. 各占位 View 显示 "M{x} 待开发" 文字
4. Tab 用 SF Symbol 图标

**DoD**：
- [ ] 5 个 Tab 可切换
- [ ] 每个 Tab 显示对应模块名
- [ ] 真机/模拟器运行无崩溃

---

## 2. 验收标准

### 2.1 功能验收

- [ ] 模拟器可运行
- [ ] iPhone 14/15 真机可运行（需先用免费 Apple ID 签名）
- [ ] 5 个 Tab 可切换，显示对应模块名
- [ ] 启动后无崩溃、无明显卡顿

### 2.2 工程验收

- [ ] 目录结构与 [05-架构设计 §5.3](../../docs/05-架构设计.md) 一致
- [ ] Info.plist 包含所有权限 key
- [ ] Git 仓库已建立，首次提交已推送
- [ ] CI workflow 跑通

### 2.3 文档验收

- [ ] 本里程碑的 DoD 全部勾选
- [ ] README.md 中添加"开发状态：M1 完成"说明

---

## 3. 风险与回退

| 风险 | 影响 | 回退 |
|------|------|------|
| Xcode 版本不匹配 | 编译失败 | 升级到 Xcode 15.0+ |
| Apple ID 签名失败 | 真机装不上 | 使用免费 Apple ID（V1.0 自用） |
| 团队成员环境差异 | 配置文件冲突 | 把 `.xcodeproj` 加入 `.gitignore`（除 `project.pbxproj`） |

---

## 4. 交付物

- [ ] 可运行的 TingBao App（M1 状态）
- [ ] 完整的目录结构
- [ ] Git 仓库 + 远程
- [ ] CI 跑通
- [ ] 截图/GIF：5 个 Tab 占位

---

> 完成后进入 [M2 · 通用基础设施](./M2-foundation.md)
