import SwiftUI

struct QuranSearchView: View {
    @EnvironmentObject private var quran: QuranStore
    @Environment(\.dismiss) private var dismiss

    let onSelect: (SearchHit) -> Void

    @State private var query: String = ""
    @State private var results: [SearchHit] = []
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                VStack(spacing: 12) {
                    searchField
                    if results.isEmpty {
                        if query.trimmingCharacters(in: .whitespaces).isEmpty {
                            EmptyStateView(title: "ابحث في القرآن",
                                           message: "اكتب كلمة أو أكثر، وسيتم تجاهل التشكيل وصيغ الألف والهمزة.",
                                           icon: "magnifyingglass")
                            Spacer()
                        } else {
                            EmptyStateView(title: "لا نتائج",
                                           message: "جرّب كلمة أقصر أو صيغة أخرى للكلمة.",
                                           icon: "text.magnifyingglass")
                            Spacer()
                        }
                    } else {
                        resultList
                    }
                }
            }
            .navigationTitle("البحث في المصحف")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("إغلاق") { dismiss() }
                        .font(Typo.medium(14))
                        .foregroundStyle(Theme.gold)
                }
            }
            .onAppear { focused = true }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.gold)
            TextField("مثال: الرحمن الرحيم", text: $query)
                .font(Typo.regular(15))
                .foregroundStyle(Theme.ink)
                .focused($focused)
                .submitLabel(.search)
                .onChange(of: query) { _, newValue in
                    results = quran.search(newValue, limit: 80)
                }
            if !query.isEmpty {
                Button {
                    query = ""
                    results = []
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.inkFaint)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                )
        )
        .padding(.horizontal, 18)
    }

    private var resultList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 8) {
                HStack {
                    Text("\(ArabicNum.string(results.count)) نتيجة")
                        .font(Typo.regular(11))
                        .foregroundStyle(Theme.inkFaint)
                    Spacer()
                }
                .padding(.horizontal, 4)

                ForEach(results) { hit in
                    Button {
                        onSelect(hit)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Text("سورة \(hit.surahName)")
                                    .font(Typo.semibold(12))
                                    .foregroundStyle(Theme.gold)
                                Text("آية \(ArabicNum.string(hit.ayah))")
                                    .font(Typo.regular(11))
                                    .foregroundStyle(Theme.inkFaint)
                                Spacer(minLength: 0)
                                Text("ص \(ArabicNum.string(hit.page))")
                                    .font(Typo.regular(10))
                                    .foregroundStyle(Theme.inkFaint)
                            }
                            Text(hit.text)
                                .font(Typo.quran(19))
                                .foregroundStyle(Theme.ink)
                                .lineSpacing(6)
                                .multilineTextAlignment(.leading)
                                .lineLimit(3)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Theme.surface.opacity(0.75))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
    }
}
