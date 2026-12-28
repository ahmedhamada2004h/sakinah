import SwiftUI
import CoreText
import UIKit

enum AppFonts {
    static let resourceNames = [
        "UthmanicHafs",
        "AmiriQuran",
        "IBMPlexSansArabic-Regular",
        "IBMPlexSansArabic-Medium",
        "IBMPlexSansArabic-SemiBold",
        "IBMPlexSansArabic-Bold"
    ]

    private static var didRegister = false

    /// Fonts are declared in Info.plist (UIAppFonts); this is a belt-and-braces
    /// registration in case the app is rebuilt with a different bundle layout.
    static func registerIfNeeded() {
        guard !didRegister else { return }
        didRegister = true
        for name in resourceNames {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            _ = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

enum Typo {
    static func quran(_ size: CGFloat) -> Font { .custom("AmiriQuran-Regular", size: size) }
    static func regular(_ size: CGFloat) -> Font { .custom("IBMPlexSansArabic-Regular", size: size) }
    static func medium(_ size: CGFloat) -> Font { .custom("IBMPlexSansArabic-Medium", size: size) }
    static func semibold(_ size: CGFloat) -> Font { .custom("IBMPlexSansArabic-SemiBold", size: size) }
    static func bold(_ size: CGFloat) -> Font { .custom("IBMPlexSansArabic-Bold", size: size) }

    static let uiFontName = "IBMPlexSansArabic-Regular"
    static let uiFontNameMedium = "IBMPlexSansArabic-Medium"
    static let uiFontNameSemibold = "IBMPlexSansArabic-SemiBold"
    static let uiFontNameBold = "IBMPlexSansArabic-Bold"
    static let quranFontName = "AmiriQuran-Regular"
    /// KFGQPC Uthmanic Script HAFS — the face the Madinah mushaf is printed with.
    static let hafsFontName = "KFGQPCUthmanicScriptHAFS"
    static let hafsFile = "UthmanicHafs"
}

extension View {
    func screenTitle() -> some View {
        self.font(Typo.bold(28))
            .foregroundStyle(Theme.ink)
    }
}
