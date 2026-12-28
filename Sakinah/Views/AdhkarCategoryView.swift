import SwiftUI

struct AdhkarCategoryView: View {
    @EnvironmentObject private var adhkar: AdhkarStore
    @Environment(\.dismiss) private var dismiss

    let category: AdhkarCategory

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        progressHeader
                        ForEach(category.items) { item in
                            itemCard(item)
                        }
                        footer
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle(category.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("إغلاق") { dismiss() }
                        .font(Typo.medium(14))
                        .foregroundStyle(Theme.gold)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        adhkar.reset(category)
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .foregroundStyle(Theme.gold)
                    }
                }
            }
        }
    }

    private var progressHeader: some View {
        HStack(spacing: 14) {
            ZStack {
                ProgressRing(progress: adhkar.fraction(in: category), lineWidth: 7)
                    .frame(width: 56, height: 56)
                Text("\(Int((adhkar.fraction(in: category) * 100).rounded()))%")
                    .font(Typo.semibold(12))
                    .foregroundStyle(Theme.ink)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(adhkar.fraction(in: category) >= 1 ? "أتممت أذكار اليوم" : "أكمل أذكار اليوم")
                    .font(Typo.semibold(15))
                    .foregroundStyle(Theme.ink)
                Text("\(ArabicNum.string(adhkar.completedCount(in: category))) من \(ArabicNum.string(category.items.count)) مكتمل")
                    .font(Typo.regular(11))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .cardStyle(padding: 14)
    }

    private func itemCard(_ item: DhikrItem) -> some View {
        let done = adhkar.isDone(item)
        let count = adhkar.count(for: item)

        return VStack(alignment: .leading, spacing: 12) {
            Text(item.text)
                .font(Typo.quran(21))
                .foregroundStyle(Theme.ink)
                .lineSpacing(9)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let note = item.note {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                    Text(note)
                        .font(Typo.regular(11))
                        .foregroundStyle(Theme.inkSoft)
                        .lineSpacing(4)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.gold.opacity(0.08))
                )
            }

            HStack(spacing: 10) {
                if !item.reference.isEmpty {
                    Text(item.reference)
                        .font(Typo.regular(10))
                        .foregroundStyle(Theme.inkFaint)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)

                if item.target == 1 {
                    Button {
                        if done {
                            adhkar.reset(item)
                        } else {
                            adhkar.increment(item)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 14, weight: .semibold))
                            Text(done ? "تم" : "أتممت")
                                .font(Typo.medium(12))
                        }
                        .foregroundStyle(done ? Theme.background : Theme.gold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule().fill(done ? Theme.gold : Theme.gold.opacity(0.12))
                        )
                    }
                    .buttonStyle(.plain)
                } else {
                    HStack(spacing: 8) {
                        Text("\(ArabicNum.string(count)) / \(ArabicNum.string(item.target))")
                            .font(Typo.semibold(12))
                            .foregroundStyle(done ? Theme.gold : Theme.inkSoft)
                        Button {
                            if done {
                                adhkar.reset(item)
                            } else {
                                adhkar.increment(item)
                            }
                        } label: {
                            Image(systemName: done ? "checkmark" : "plus")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(done ? Theme.background : Theme.ink)
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(done ? Theme.gold : Theme.gold.opacity(0.18)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .cardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(done ? Theme.gold.opacity(0.6) : Color.clear, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if !done {
                adhkar.increment(item)
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 6) {
            Ornament(width: 80)
            Text("العداد يُصفَّر تلقائيًا مع بداية كل يوم")
                .font(Typo.regular(10))
                .foregroundStyle(Theme.inkFaint)
        }
        .padding(.top, 8)
    }
}
