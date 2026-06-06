import SwiftUI
import SwiftData

struct ProfileTabView: View {
    @Bindable var appConfig: AppConfig = AppConfig.shared
    @Bindable var featureGate: FeatureGate = .shared
    @Bindable var llmClient: LLMClient = .shared
    
    @State private var showUsageStats = false
    @State private var showLLMSettings = false
    @State private var showAbout = false
    @State private var showImportExport = false
    @State private var showTravelStats = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: TBSpacing.md) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.tbPrimary)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(appConfig.nickname)")
                                .font(TBFont.title3)
                            Text("婷婷的锦囊 V1.0")
                                .font(TBFont.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, TBSpacing.xs)
                }
                
                Section("个人") {
                    HStack {
                        Image(systemName: "person.text.rectangle")
                            .foregroundStyle(.tbPrimary)
                        Text("昵称")
                        Spacer()
                        TextField("昵称", text: $appConfig.nickname)
                            .multilineTextAlignment(.trailing)
                            .foregroundStyle(.secondary)
                            .onSubmit {
                                appConfig.save()
                            }
                    }
                }
                
                Section("AI 服务") {
                    NavigationLink {
                        LLMSettingsView()
                    } label: {
                        HStack {
                            Image(systemName: "sparkles")
                                .foregroundStyle(.tbPrimary)
                            Text("LLM 配置")
                            Spacer()
                            Text(appConfig.llmProviderName)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Button {
                        showUsageStats = true
                    } label: {
                        HStack {
                            Image(systemName: "chart.bar")
                                .foregroundStyle(.tbAccent)
                            Text("用量统计")
                            Spacer()
                            Text("\(featureGate.totalUsageCount()) 次")
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                }
                
                Section("外观") {
                    Picker(selection: $appConfig.theme) {
                        ForEach(ThemeConfig.allCases) { theme in
                            Text(theme.displayName).tag(theme)
                        }
                    } label: {
                        HStack {
                            Image(systemName: "paintbrush")
                                .foregroundStyle(.tbAccent)
                            Text(AppText.theme.localized)
                        }
                    }
                    .onChange(of: appConfig.theme) { _, _ in
                        appConfig.save()
                    }
                }
                
                Section("数据") {
                    Button {
                        showImportExport = true
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up.on.square")
                                .foregroundStyle(.tbAccent)
                            Text("导入/导出")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                    
                    Button {
                        showTravelStats = true
                    } label: {
                        HStack {
                            Image(systemName: "airplane")
                                .foregroundStyle(.tbAccent)
                            Text("旅行统计")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                }
                
                Section("关于") {
                    Button {
                        showAbout = true
                    } label: {
                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundStyle(.tbPrimary)
                            Text(AppText.about.localized)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
            .navigationTitle("我的")
            .sheet(isPresented: $showUsageStats) {
                NavigationStack {
                    UsageStatsView()
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("完成") { showUsageStats = false }
                            }
                        }
                }
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            .sheet(isPresented: $showImportExport) {
                ImportExportView()
            }
            .sheet(isPresented: $showTravelStats) {
                NavigationStack {
                    TravelStatsView()
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("完成") { showTravelStats = false }
                            }
                        }
                }
            }
        }
    }
}
