import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255.0,
                  green: CGFloat((hex >> 8) & 0xFF) / 255.0,
                  blue: CGFloat(hex & 0xFF) / 255.0,
                  alpha: alpha)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255.0,
                  green: Double((hex >> 8) & 0xFF) / 255.0,
                  blue: Double(hex & 0xFF) / 255.0,
                  opacity: alpha)
    }

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

enum Theme {
    static let background = Color.adaptive(light: 0xF7F2E6, dark: 0x08100D)
    static let backgroundDeep = Color.adaptive(light: 0xEDE4CF, dark: 0x050A08)
    static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x101B17)
    static let surfaceAlt = Color.adaptive(light: 0xFBF6EA, dark: 0x15231E)
    static let paper = Color.adaptive(light: 0xFCF8EC, dark: 0x0D1814)
    static let ink = Color.adaptive(light: 0x14201B, dark: 0xF4EFE3)
    static let inkSoft = Color.adaptive(light: 0x5C6A61, dark: 0xAAB4AD)
    static let inkFaint = Color.adaptive(light: 0x8A948C, dark: 0x6E7A72)
    static let gold = Color.adaptive(light: 0xA8802C, dark: 0xD4AF5F)
    static let goldBright = Color.adaptive(light: 0xC39A3E, dark: 0xEDDCA4)
    static let goldDeep = Color.adaptive(light: 0x7A5B1C, dark: 0xA8863C)
    static let emerald = Color.adaptive(light: 0x1B4B3A, dark: 0x2E7A5E)
    static let emeraldDeep = Color.adaptive(light: 0x123528, dark: 0x0E2A21)
    static let hairline = Color.adaptive(light: 0xE4DAC3, dark: 0x22322B)
    static let danger = Color.adaptive(light: 0x9B2C2C, dark: 0xE07A6A)

    static var goldGradient: LinearGradient {
        LinearGradient(colors: [goldBright, gold, goldDeep],
                       startPoint: .topLeading,
                       endPoint: .bottomTrailing)
    }

    static var cardGradient: LinearGradient {
        LinearGradient(colors: [surfaceAlt, surface],
                       startPoint: .top,
                       endPoint: .bottom)
    }
}

/// Full-screen background: deep gradient plus two soft light pools.
struct ScreenBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.background, Theme.backgroundDeep],
                           startPoint: .top,
                           endPoint: .bottom)
            Circle()
                .fill(Theme.gold.opacity(0.10))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .offset(x: -120, y: -260)
            Circle()
                .fill(Theme.emerald.opacity(0.16))
                .frame(width: 360, height: 360)
                .blur(radius: 110)
                .offset(x: 150, y: 300)
        }
        .ignoresSafeArea()
    }
}
