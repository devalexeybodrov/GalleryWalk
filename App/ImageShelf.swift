import UIKit

@MainActor
final class ImageShelf {
    typealias Fetch = (URL) async throws -> Data

    private let fetch: Fetch
    private let files: ImageFiles?
    private let memory = NSCache<NSURL, UIImage>()
    private var pending: [URL: Task<UIImage, Error>] = [:]

    init(files: ImageFiles? = nil, fetch: @escaping Fetch = Museum.download) {
        self.files = files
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

        let task = Task { [fetch, files] () throws -> UIImage in
            if let data = await files?.read(url), let cached = UIImage(data: data) {
                return cached
            }
            let data = try await fetch(url)
            guard let image = UIImage(data: data) else { throw URLError(.cannotDecodeContentData) }
            await files?.save(data, for: url)
            return image
        }
        pending[url] = task
        defer { pending[url] = nil }
        let image = try await task.value
        memory.setObject(image, forKey: url as NSURL)
        return image
    }
}
