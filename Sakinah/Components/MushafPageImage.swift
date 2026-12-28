import SwiftUI

/// One mushaf page drawn as an image on the app's paper colour.
struct MushafPageImage: View {
    @ObservedObject var store: MushafImageStore
    let page: Int
    let onRetry: () -> Void

    var body: some View {
        Group {
            if let image = store.displayImage(page: page) {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
            } else if store.didFail(page: page) {
                failure
            } else {
                loading
                    .onAppear { store.load(page: page) }
            }
        }
    }

    private var loading: some View {
        VStack(spacing: 14) {
            ProgressView()
                .tint(Theme.gold)
            Text("جارٍ تحميل الصفحة…")
                .font(Typo.regular(12))
                .foregroundStyle(Theme.inkSoft)
            Text("تُحمَّل كل صفحة مرة واحدة وتبقى على جهازك")
                .font(Typo.regular(10))
                .foregroundStyle(Theme.inkFaint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    private var failure: some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.gold)
            Text("تعذّر تحميل صورة الصفحة")
                .font(Typo.semibold(14))
                .foregroundStyle(Theme.ink)
            Text("تحقّق من الاتصال ثم أعد المحاولة، أو اقرأ الصفحة بالنص.")
                .font(Typo.regular(11))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            Button(action: onRetry) {
                Text("إعادة المحاولة")
                    .font(Typo.semibold(13))
                    .foregroundStyle(Theme.background)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(Theme.goldGradient))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
