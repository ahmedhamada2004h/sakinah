import SwiftUI

/// Thin gold rule with a diamond in the middle.
struct Ornament: View {
    var width: CGFloat = 120
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Theme.gold.opacity(0.45))
                .frame(height: 1)
            Diamond()
                .fill(Theme.gold)
                .frame(width: 6, height: 6)
            Rectangle()
                .fill(Theme.gold.opacity(0.45))
                .frame(height: 1)
        }
        .frame(width: width)
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typo.semibold(18))
                    .foregroundStyle(Theme.ink)
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(Typo.regular(12))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            Spacer()
            if let trailing = trailing {
                Text(trailing)
                    .font(Typo.medium(13))
                    .foregroundStyle(Theme.gold)
            }
        }
    }
}

struct CardBackground: ViewModifier {
    var radius: CGFloat = 22
    var padding: CGFloat = 18
    var bordered: Bool = true

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .stroke(Theme.hairline, lineWidth: bordered ? 1 : 0)
                    )
                    .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 8)
            )
    }
}

extension View {
    func cardStyle(radius: CGFloat = 22, padding: CGFloat = 18, bordered: Bool = true) -> some View {
        modifier(CardBackground(radius: radius, padding: padding, bordered: bordered))
    }
}

struct ProgressRing: View {
    var progress: Double
    var lineWidth: CGFloat = 8
    var gradient: LinearGradient = Theme.goldGradient

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.gold.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(progress, 1)))
                .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct CountBadge: View {
    let text: String
    var filled: Bool = false

    var body: some View {
        Text(text)
            .font(Typo.semibold(12))
            .foregroundStyle(filled ? Theme.background : Theme.gold)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(filled ? Theme.gold : Theme.gold.opacity(0.12))
            )
    }
}

struct IconBadge: View {
    let systemName: String
    var size: CGFloat = 18

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(Theme.gold)
            .frame(width: size * 2.2, height: size * 2.2)
            .background(
                Circle()
                    .fill(Theme.gold.opacity(0.12))
            )
    }
}

struct GoldButton: View {
    let title: String
    var icon: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(Typo.semibold(16))
            }
            .foregroundStyle(Theme.background)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.goldGradient)
            )
        }
        .buttonStyle(.plain)
    }
}

struct SoftButton: View {
    let title: String
    var icon: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                }
                Text(title)
                    .font(Typo.medium(15))
            }
            .foregroundStyle(Theme.gold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.gold.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Theme.gold.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    var icon: String = "sparkles"

    var body: some View {
        VStack(spacing: 12) {
            IconBadge(systemName: icon, size: 22)
            Text(title)
                .font(Typo.semibold(16))
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(Typo.regular(13))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}
