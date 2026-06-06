import SwiftUI

extension Color {
    static let tbPrimary = Color("TingBaoPrimary", bundle: .main)
    static let tbSecondary = Color("TingBaoSecondary", bundle: .main)
    static let tbAccent = Color("TingBaoAccent", bundle: .main)
    static let tbText = Color("TingBaoText", bundle: .main)
    static let tbSubtle = Color("TingBaoSubtle", bundle: .main)
    
    static let tbSuccess = Color.green
    static let tbWarning = Color.orange
    static let tbError = Color.red
    static let tbInfo = Color.blue
}

extension Color {
    static let backgroundPrimary = Color(.systemBackground)
    static let backgroundSecondary = Color(.secondarySystemBackground)
    static let backgroundTertiary = Color(.tertiarySystemBackground)
}
