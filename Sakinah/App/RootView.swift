import SwiftUI
import UIKit

final class AppRouter: ObservableObject {
    @Published var tab: Int = 0
    @Published var quranPage: Int? = nil
    @Published var adhkarCategoryID: String? = nil

    func openQuran(page: Int) {
        quranPage = page
        tab = 1
    }

    func openAdhkar(_ id: String) {
        adhkarCategoryID = id
        tab = 2
    }
}

struct RootView: View {
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        TabView(selection: $router.tab) {
            HomeView()
                .tag(0)
                .tabItem { Label("الرئيسية", systemImage: "house.fill") }

            QuranReaderView()
                .tag(1)
                .tabItem { Label("المصحف", systemImage: "book.closed.fill") }

            AdhkarView()
                .tag(2)
                .tabItem { Label("الأذكار", systemImage: "sparkles") }

            QiblaView()
                .tag(3)
                .tabItem { Label("القبلة", systemImage: "location.north.line.fill") }

            TasbihView()
                .tag(4)
                .tabItem { Label("المسبحة", systemImage: "circle.hexagongrid.fill") }
        }
        .onAppear {
            // On iOS 26 the system draws the Liquid Glass tab bar itself; the
            // custom appearance is only needed on earlier systems.
            if #unavailable(iOS 26.0) {
                configureTabBar()
            }
        }
    }

    private func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: 0x0B1512) : UIColor(hex: 0xFBF6EA)
        }
        appearance.shadowColor = UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: 0x22322B) : UIColor(hex: 0xE4DAC3)
        }
        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: 0x6E7A72) : UIColor(hex: 0x8A948C)
        }
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? UIColor(hex: 0x6E7A72) : UIColor(hex: 0x8A948C)
            },
            .font: UIFont(name: Typo.uiFontNameMedium, size: 10) ?? UIFont.systemFont(ofSize: 10)
        ]
        itemAppearance.selected.iconColor = UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: 0xD4AF5F) : UIColor(hex: 0xA8802C)
        }
        itemAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? UIColor(hex: 0xD4AF5F) : UIColor(hex: 0xA8802C)
            },
            .font: UIFont(name: Typo.uiFontNameSemibold, size: 10) ?? UIFont.boldSystemFont(ofSize: 10)
        ]
        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
