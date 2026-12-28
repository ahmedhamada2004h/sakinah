import SwiftUI
import UIKit

/// Renders one Madani mushaf page as a single justified right-to-left text block,
/// with surah headers and the basmala woven in where a surah begins.
struct MushafPageText: UIViewRepresentable {
    let page: MushafPage
    let surahs: [Int: SurahMeta]
    let basmala: String
    let fontSize: CGFloat
    let lineSpacing: CGFloat
    let textColor: UIColor
    let accentColor: UIColor

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.isEditable = false
        view.isSelectable = false
        view.isScrollEnabled = false
        view.backgroundColor = .clear
        view.textContainerInset = UIEdgeInsets(top: 4, left: 6, bottom: 4, right: 6)
        view.textContainer.lineFragmentPadding = 0
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        view.attributedText = buildText()
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        let width = proposal.width ?? 320
        let size = uiView.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
        return CGSize(width: width, height: size.height)
    }

    private func buildText() -> NSAttributedString {
        let body = UIFont(name: Typo.quranFontName, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
        let headerFont = UIFont(name: Typo.uiFontNameSemibold, size: max(11, fontSize * 0.62))
            ?? UIFont.boldSystemFont(ofSize: max(11, fontSize * 0.62))

        let bodyStyle = NSMutableParagraphStyle()
        bodyStyle.alignment = .justified
        bodyStyle.baseWritingDirection = .rightToLeft
        bodyStyle.lineSpacing = lineSpacing
        bodyStyle.lineBreakMode = .byWordWrapping

        let centerStyle = NSMutableParagraphStyle()
        centerStyle.alignment = .center
        centerStyle.baseWritingDirection = .rightToLeft
        centerStyle.lineSpacing = 6

        let result = NSMutableAttributedString()

        func append(_ text: String, font: UIFont, color: UIColor, style: NSParagraphStyle) {
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: style
            ]
            result.append(NSAttributedString(string: text, attributes: attributes))
        }

        for ayah in page.ayahs {
            if ayah.a == 1 {
                let name = surahs[ayah.s]?.name ?? ""
                append("\n", font: body, color: textColor, style: centerStyle)
                append("سورة \(name)", font: headerFont, color: accentColor, style: centerStyle)
                append("\n", font: body, color: textColor, style: centerStyle)
                if let meta = surahs[ayah.s], meta.basmala, !basmala.isEmpty {
                    append(basmala, font: body, color: accentColor, style: centerStyle)
                    append("\n", font: body, color: textColor, style: centerStyle)
                }
            }
            append(ayah.t, font: body, color: textColor, style: bodyStyle)
            append(" ", font: body, color: textColor, style: bodyStyle)
            append("\u{06DD}", font: body, color: accentColor, style: bodyStyle)
            append(ArabicNum.string(ayah.a), font: body, color: accentColor, style: bodyStyle)
            append(" ", font: body, color: textColor, style: bodyStyle)
        }

        return result
    }
}
