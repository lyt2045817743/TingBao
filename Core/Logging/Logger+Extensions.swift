import Foundation
import os

extension Logger {
    static let subsystem = "com.tingbao.app"
    
    static let app = Logger(subsystem: subsystem, category: "App")
    static let persistence = Logger(subsystem: subsystem, category: "Persistence")
    static let llm = Logger(subsystem: subsystem, category: "LLM")
    static let speech = Logger(subsystem: subsystem, category: "Speech")
    static let home = Logger(subsystem: subsystem, category: "Home")
    static let travel = Logger(subsystem: subsystem, category: "Travel")
    static let featureGate = Logger(subsystem: subsystem, category: "FeatureGate")
    static let ui = Logger(subsystem: subsystem, category: "UI")
}
