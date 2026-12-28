import UIKit

enum MushafPageTextBuilder {
    static func build(ayahs: [Ayah], surahs: [Int: SurahMeta], basmala: String, fontSize: CGFloat, lineSpacing: CGFloat, textColor: UIColor, accentColor: UIColor) -> NSAttributedString {
        let hafs = UIFont(name: Typo.hafsFontName, size: fontSize)
        let amiri = UIFont(name: Typo.quranFontName, size: fontSize)
        let body = hafs ?? amiri ?? UIFont.systemFont(ofSize: fontSize)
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

        for ayah in ayahs {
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
