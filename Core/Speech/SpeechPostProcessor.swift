import Foundation

protocol SpeechPostProcessor: Sendable {
    var name: String { get }
    func process(_ transcript: String) -> String
}

final class RuleBasedSpeechPostProcessor: SpeechPostProcessor, @unchecked Sendable {
    let name = "规则简化"
    
    private let fillerWords: Set<String> = [
        "那个", "那个那个", "嗯", "呃", "啊", "哦", "这个", "这个这个",
        "然后", "就是", "就是说", "其实", "其实呢", "对了", "话说",
        "嗯哼", "嗯嗯", "欸", "哎", "嘛", "咯"
    ]
    
    private let redundantPhrases: [String: String] = [
        "我记得好像是": "",
        "我想想": "",
        "应该是": "",
        "大概是": "",
        "差不多是": "",
        "那啥": "",
        "之类的": "",
        "什么的": ""
    ]
    
    func process(_ transcript: String) -> String {
        var result = transcript
        
        for phrase in fillerWords {
            result = result.replacingOccurrences(of: phrase, with: "", options: .literal)
        }
        
        for (phrase, replacement) in redundantPhrases {
            result = result.replacingOccurrences(of: phrase, with: replacement, options: .literal)
        }
        
        result = result.replacingOccurrences(of: "  ", with: " ")
        result = result.replacingOccurrences(of: "。。", with: "。")
        result = result.replacingOccurrences(of: "，，", with: "，")
        result = result.replacingOccurrences(of: "。。", with: "。")
        
        result = result.trimmingCharacters(in: .whitespacesAndNewlines)
        result = result.trimmingCharacters(in: CharacterSet(charactersIn: "，。！？、 "))
        
        if !result.isEmpty && !result.hasSuffix("。") && !result.hasSuffix("！") && !result.hasSuffix("？") {
            result += "。"
        }
        
        return result
    }
}

final class LLMBasedSpeechPostProcessor: SpeechPostProcessor, @unchecked Sendable {
    let name = "AI 简化"
    private let llmClient: LLMClient
    
    init(llmClient: LLMClient = .shared) {
        self.llmClient = llmClient
    }
    
    func process(_ transcript: String) -> String {
        // V1.0 不使用，作为 V2.0+ 的占位
        return RuleBasedSpeechPostProcessor().process(transcript)
    }
}
