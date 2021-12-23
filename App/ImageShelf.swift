import UIKit

@MainActor
final class ImageShelf {
    typealias Fetch = (URL) async throws -> Data

    private let fetch: Fetch
    private let memory = NSCache<NSURL, UIImage>()
    private var pending: [URL: Task<UIImage, Error>] = [:]

    init(fetch: @escaping Fetch = Museum.download) {
        self.fetch = fetch
        memory.countLimit = 8
    }

    func image(at url: URL) async throws -> UIImage {
        if let image = memory.object(forKey: url as NSURL) {
            return image
        }
        if let task = pending[url] {
            return try await task.value
        }

        let task = Task { [fetch] () throws -> UIImage in
            let data = try await fetch(url)
            guard let image = UIImage(data: data) else { throw URLError(.cannotDecodeContentData) }
            return image
        }
        pending[url] = task
        defer { pending[url] = nil }
        let image = try await task.value
        memory.setObject(image, forKey: url as NSURL)
        return image
    }
}
