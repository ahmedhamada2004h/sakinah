import Foundation
import SwiftUI
import UIKit

/// Loads mushaf page images: bundled cache first, then a one-time download that is
/// kept on disk forever. Pages are 1080x1440 WebP (transparent ink) so the app can
/// draw them on its own paper colour at full sharpness.
final class MushafImageStore: ObservableObject {
    @Published private(set) var loadingPages: Set<Int> = []
    @Published private(set) var failedPages: Set<Int> = []
    @Published private(set) var cachedCount: Int = 0

    private var memory: [Int: UIImage] = [:]
    private var inFlight: Set<Int> = []

    static let sourceBase = "https://cdn.jsdelivr.net/gh/Miftah-Fentaw/Quran-Images@main/webp/"

    private var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("MushafPages", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    init() {
        cachedCount = (try? FileManager.default.contentsOfDirectory(atPath: directory.path).count) ?? 0
    }

    func fileURL(page: Int) -> URL {
        directory.appendingPathComponent(String(format: "%03d.webp", page))
    }

    func remoteURL(page: Int) -> URL? {
        guard page >= 1, page <= 604 else { return nil }
        return URL(string: MushafImageStore.sourceBase + String(format: "%03d.webp", page))
    }

    func isCached(page: Int) -> Bool {
        FileManager.default.fileExists(atPath: fileURL(page: page).path)
    }

    func cachedImage(page: Int) -> UIImage? {
        if let image = memory[page] { return image }
        let url = fileURL(page: page)
        guard let data = try? Data(contentsOf: url), let image = UIImage(data: data) else { return nil }
        memory[page] = image
        return image
    }

    func isLoading(page: Int) -> Bool { loadingPages.contains(page) }
    func didFail(page: Int) -> Bool { failedPages.contains(page) }

    func load(page: Int) {
        guard page >= 1, page <= 604 else { return }
        if cachedImage(page: page) != nil { return }
        if inFlight.contains(page) { return }
        guard let url = remoteURL(page: page) else { return }
        inFlight.insert(page)
        loadingPages.insert(page)
        failedPages.remove(page)

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.inFlight.remove(page)
                self.loadingPages.remove(page)
                guard error == nil, let data = data, let image = UIImage(data: data) else {
                    self.failedPages.insert(page)
                    return
                }
                self.memory[page] = image
                try? data.write(to: self.fileURL(page: page), options: .atomic)
                self.cachedCount = (try? FileManager.default.contentsOfDirectory(atPath: self.directory.path).count) ?? 0
                self.prefetch(page + 1)
                self.prefetch(page - 1)
            }
        }.resume()
    }

    func prefetch(_ page: Int) {
        guard page >= 1, page <= 604 else { return }
        guard !isCached(page: page), !inFlight.contains(page) else { return }
        load(page: page)
    }

    func retry(page: Int) {
        failedPages.remove(page)
        load(page: page)
    }
}
