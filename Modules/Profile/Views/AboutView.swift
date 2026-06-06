import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: TBSpacing.lg) {
                    VStack(spacing: TBSpacing.md) {
                        Image(systemName: "book.pages.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.tbPrimary)
                        
                        Text("婷婷的锦囊")
                            .font(TBFont.largeTitle)
                        
                        Text("TingBao V1.0")
                            .font(TBFont.body)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, TBSpacing.xl)
                    
                    VStack(alignment: .leading, spacing: TBSpacing.md) {
                        sectionTitle("关于")
                        sectionContent("""
                            婷婷的锦囊是一个本地优先的 iPhone App，让生活的方方面面可被记录、被找回、被丰富。
                            
                            V1.0 包含两个核心模块：
                            • 婷婷的家：物品位置记录、找物、购物清单
                            • 婷婷的旅行：城市/景点/见闻 + AI 介绍
                            """)
                        
                        sectionTitle("设计原则")
                        sectionContent("""
                            • 本地优先：所有数据存在自己的设备上
                            • 隐私可控：敏感数据可完全离线
                            • 语音友好：手被占用时也能用
                            • AI 加持：可插拔 LLM Provider
                            """)
                        
                        sectionTitle("技术栈")
                        sectionContent("""
                            • Swift 5.9 + SwiftUI
                            • SwiftData 持久化
                            • SFSpeechRecognizer 语音识别
                            • MiniMax M3 LLM Provider
                            """)
                        
                        sectionTitle("隐私")
                        sectionContent("""
                            本应用：
                            • 不收集任何遥测数据
                            • 不使用第三方分析 SDK
                            • LLM 调用前会自动脱敏
                            • 所有数据仅存储在您的设备上
                            """)
                        
                        sectionTitle("反馈")
                        sectionContent("如有问题或建议，请在项目仓库提 Issue。")
                    }
                    .padding(.horizontal, TBSpacing.md)
                    
                    Spacer()
                }
            }
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
    
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(TBFont.title3)
            .foregroundStyle(.tbPrimary)
    }
    
    private func sectionContent(_ text: String) -> some View {
        Text(text)
            .font(TBFont.body)
            .foregroundStyle(.primary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    AboutView()
}
