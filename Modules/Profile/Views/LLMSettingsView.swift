import SwiftUI

struct LLMSettingsView: View {
    @Bindable var appConfig: AppConfig = AppConfig.shared
    @Bindable var llmClient: LLMClient = .shared
    
    @State private var newProviderName: String = "MiniMax M3"
    @State private var newModel: String = "MiniMax-M3"
    @State private var newApiKey: String = ""
    
    var body: some View {
        Form {
            Section {
                Picker("服务", selection: $appConfig.llmProviderName) {
                    Text("MiniMax M3").tag("MiniMax M3")
                    Text("Mock（测试用）").tag("Mock")
                }
                .onChange(of: appConfig.llmProviderName) { _, _ in
                    appConfig.save()
                }
                
                TextField("模型名", text: $appConfig.llmModel)
                    .onChange(of: appConfig.llmModel) { _, _ in
                        appConfig.save()
                    }
            } header: {
                Text("LLM Provider")
            } footer: {
                Text("默认使用 MiniMax M3。如需切换，请修改。"
                     + "如果留空 API Key，将使用 Mock 模式（返回示例文本）。")
            }
            
            Section {
                SecureField("API Key", text: $appConfig.llmApiKey)
                    .onChange(of: appConfig.llmApiKey) { _, _ in
                        appConfig.save()
                    }
            } header: {
                Text("API Key")
            } footer: {
                Text("Key 存储在 UserDefaults 中，V1.0 自用，V2.0+ 改用 Keychain。")
            }
            
            Section("用量限制") {
                Stepper("每日软上限：\(appConfig.dailySoftLimit)", value: $appConfig.dailySoftLimit, in: 10...10000, step: 10)
                    .onChange(of: appConfig.dailySoftLimit) { _, _ in
                        appConfig.save()
                    }
                Stepper("每月软上限：\(appConfig.monthlySoftLimit)", value: $appConfig.monthlySoftLimit, in: 100...100000, step: 100)
                    .onChange(of: appConfig.monthlySoftLimit) { _, _ in
                        appConfig.save()
                    }
            }
            
            Section {
                Button {
                    appConfig.save()
                    llmClient.refreshFromConfig()
                    ToastManager.shared.show("已更新 LLM 配置", variant: .success)
                } label: {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("应用配置")
                    }
                }
            }
        }
        .navigationTitle("LLM 配置")
        .navigationBarTitleDisplayMode(.inline)
    }
}
