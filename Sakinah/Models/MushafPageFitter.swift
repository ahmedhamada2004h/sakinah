import Foundation
import UIKit
import CoreText

/// Works out the font size and line spacing that make one page's text block fill
/// the available height, within sane bounds.
enum MushafPageFitter {
    static let minSize: CGFloat = 17
    static let maxSize: CGFloat = 34

    static func fitted(ayahs: [Ayah],
                       surahs: [Int: SurahMeta],
                       basmala: String,
                       width: CGFloat,
                       height: CGFloat) -> (size: CGFloat, spacing: CGFloat) {
        guard width > 40, height > 80 else { return (22, 8) }

        // One measurement at a reference size: Amiri Quran scales linearly enough
        // for this to hold, and it gives the real line count for this page.
        let reference: CGFloat = 20
        let probe = MushafPageTextBuilder.build(ayahs: ayahs,
                                                surahs: surahs,
                                                basmala: basmala,
                                                fontSize: reference,
                                                lineSpacing: 0,
                                                textColor: .black,
                                                accentColor: .black)
        let framesetter = CTFramesetterCreateWithAttributedString(probe as CFAttributedString)
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: width, height: 100000), transform: nil)
        let frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(0, 0), path, nil)
        let lines = CTFrameGetLines(frame) as? [CTLine] ?? []
        let lineCount = max(1, lines.count)

        var measured = CGSize.zero
        CTFramesetterSuggestFrameSizeWithConstraints(framesetter,
                                                     CFRangeMake(0, 0),
                                                     nil,
                                                     CGSize(width: width, height: 100000),
                                                     &measured)
        let lineHeightAtReference = max(measured.height / CGFloat(lineCount), 1)
        let ratio = lineHeightAtReference / reference

        let targetLineHeight = height / CGFloat(lineCount)
        let size = min(maxSize, max(minSize, targetLineHeight / ratio))
        let spacing = max(0, min(size * 1.1, targetLineHeight - size * ratio))
        return (size.rounded(), spacing.rounded())
    }
}
