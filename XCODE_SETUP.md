# Xcode 项目设置指南

## 如何在 Xcode 中创建项目

### 1. 创建新的 Xcode 项目

1. 打开 Xcode
2. 选择 **File > New > Project...**
3. 选择 **iOS > App**，点击 Next
4. 填写以下信息：
   - Product Name: `TingBao`
   - Team: 选择你的开发团队（或 None）
   - Organization Identifier: `com.tingbao`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Storage: `None`（SwiftData 后续手动配置）
5. 点击 Create，选择项目保存位置为当前目录

### 2. 配置项目结构

项目创建后，按照以下步骤配置：

#### 2.1 配置 Info.plist
在 Xcode 中打开 `TingBao/Info.plist`，添加以下键值对：

```xml
<key>NSSpeechRecognitionUsageDescription</key>
<string>用于识别您的语音以快速记录物品位置</string>
<key>NSMicrophoneUsageDescription</key>
<string>用于录制您的语音输入</string>
<key>NSCameraUsageDescription</key>
<string>用于给物品拍照存档</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>用于从相册选择物品照片</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>用于保存照片到相册</string>
```

#### 2.2 配置 Deployment Target
- 在项目设置中，将 **iOS Deployment Target** 设置为 `17.0`
- 将 Display Name 设置为 `婷婷的锦囊`

### 3. 使用现有源代码

项目脚手架已创建在以下位置：
- `App/` - App 入口和 RootView
- `Modules/Home/Views/` - 首页模块视图
- `Modules/Travel/Views/` - 旅行模块视图
- `Modules/Profile/Views/` - 个人中心视图
- `Modules/Inspiration/Views/` - 灵感模块视图
- `Resources/Info.plist` - 权限配置文件

你可以直接将这些文件拖入 Xcode 项目中使用。

### 4. Git 配置

项目已初始化 Git，首次提交已创建。你可以：
```bash
git branch -m main  # 将默认分支重命名为 main
```
