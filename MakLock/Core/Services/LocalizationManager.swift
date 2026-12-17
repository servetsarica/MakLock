import Foundation
import SwiftUI

/// Manages in-app language selection across SwiftUI views and AppKit strings.
final class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()

    private static let storageKey = "MakLock.appLanguage"

    @Published var selectedLanguage: String {
        didSet {
            UserDefaults.standard.set(selectedLanguage, forKey: Self.storageKey)
            if selectedLanguage == "system" {
                UserDefaults.standard.removeObject(forKey: "AppleLanguages")
            } else {
                UserDefaults.standard.set([selectedLanguage], forKey: "AppleLanguages")
            }
        }
    }

    var locale: Locale {
        selectedLanguage == "system" ? .autoupdatingCurrent : Locale(identifier: selectedLanguage)
    }

    private init() {
        self.selectedLanguage = UserDefaults.standard.string(forKey: Self.storageKey) ?? "system"
    }

    static func localized(_ key: String.LocalizationValue) -> String {
        String(localized: key, locale: shared.locale)
    }
}
