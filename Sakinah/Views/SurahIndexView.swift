import SwiftUI

struct IndexTarget: Equatable {
    let page: Int
    let surah: Int
    let ayah: Int
}

struct SurahIndexView: View {
    @EnvironmentObject private var quran: QuranStore
    @Environment(\.dismiss) private var dismiss

    let onSelect: (IndexTarget) -> Void

    @State private var mode: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                VStack(spacing: 12) {
                    Picker("", selection: $mode) {
                        Text("السور").tag(0)
                        Text("الأجزاء").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 18)

                    if mode == 0 {
                        surahList
                    } else {
                        juzGrid
                    }
                }
            }
            .navigationTitle("فهرس المصحف")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("إغلاق") { dismiss() }
                        .font(Typo.medium(14))
                        .foregroundStyle(Theme.gold)
                }
            }
        }
    }

    private var surahList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 8) {
                ForEach(quran.surahs) { surah in
                    Button {
                        onSelect(IndexTarget(page: surah.page, surah: surah.n, ayah: 1))
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                Diamond()
                                    .stroke(Theme.gold.opacity(0.5), lineWidth: 1)
                                    .frame(width: 30, height: 30)
                                Text(ArabicNum.string(surah.n))
                                    .font(Typo.semibold(11))
                                    .foregroundStyle(Theme.gold)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("سورة \(surah.name)")
                                    .font(Typo.semibold(16))
                                    .foregroundStyle(Theme.ink)
                                Text("\(surah.typeArabic) · \(ArabicNum.string(surah.ayahs)) آية")
                                    .font(Typo.regular(11))
                                    .foregroundStyle(Theme.inkFaint)
                            }
                            Spacer(minLength: 0)
                            Text("ص \(ArabicNum.string(surah.page))")
                                .font(Typo.medium(11))
                                .foregroundStyle(Theme.inkSoft)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Theme.surface.opacity(0.6))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
    }

    private var juzGrid: some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 10)], spacing: 10) {
                ForEach(1...30, id: \.self) { juz in
                    Button {
                        onSelect(IndexTarget(page: juzPage(juz), surah: 0, ayah: 0))
                    } label: {
                        VStack(spacing: 4) {
                            Text("الجزء \(ArabicNum.string(juz))")
                                .font(Typo.semibold(14))
                                .foregroundStyle(Theme.ink)
                            Text("صفحة \(ArabicNum.string(juzPage(juz)))")
                                .font(Typo.regular(10))
                                .foregroundStyle(Theme.inkFaint)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Theme.surface.opacity(0.6))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
    }

    private func juzPage(_ juz: Int) -> Int {
        quran.pageForJuzStart(juz)
    }
}
