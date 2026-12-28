import SwiftUI
import UIKit

/// Renders one Madani mushaf page as a single justified right-to-left text block,
/// with surah headers and the basmala woven in where a surah begins.
struct MushafPageText: UIViewRepresentable {
    let ayahs: [Ayah]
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
        MushafPageTextBuilder.build(ayahs: ayahs,
                                   surahs: surahs,
                                   basmala: basmala,
                                   fontSize: fontSize,
                                   lineSpacing: lineSpacing,
                                   textColor: textColor,
                                   accentColor: accentColor)
    }
}
