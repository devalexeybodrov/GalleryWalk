import Foundation

actor ImageFiles {
    private let folder: URL

    init(folder: URL) {
        self.folder = folder
    }

    static func cache() -> ImageFiles? {
        let folders = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)
        return folders.first.map { ImageFiles(folder: $0.appendingPathComponent("GalleryWalk")) }
    }

    func read(_ url: URL) -> Data? {
        try? Data(contentsOf: file(for: url))
    }

    func save(_ data: Data, for url: URL) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: file(for: url), options: .atomic)
        } catch {
            // A full disk should not stop an image from appearing.
        }
    }

    private func file(for url: URL) -> URL {
        let name = Data(url.absoluteString.utf8).base64EncodedString().replacingOccurrences(of: "/", with: "_")
        return folder.appendingPathComponent(name)
    }
}
