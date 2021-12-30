@testable import GalleryWalk
import XCTest

final class ImageShelfTests: XCTestCase {
    private func sample() -> Data {
        UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).pngData { context in
            UIColor.orange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
    }

    @MainActor
    func testASecondLookupUsesTheSameImage() async throws {
        let url = try XCTUnwrap(Artwork.collection.first?.imageURL)
        var calls = 0
        let shelf = ImageShelf { _ in
            calls += 1
            return self.sample()
        }
        let first = try await shelf.image(at: url)
        let second = try await shelf.image(at: url)
        XCTAssertTrue(first === second)
        XCTAssertEqual(calls, 1)
    }

    @MainActor
    func testBrokenDataCanBeRetried() async throws {
        let url = try XCTUnwrap(Artwork.collection.first?.imageURL)
        var calls = 0
        let shelf = ImageShelf { _ in
            calls += 1
            return calls == 1 ? Data() : self.sample()
        }
        do {
            _ = try await shelf.image(at: url)
            XCTFail("Empty bytes should fail")
        } catch let error as URLError {
            XCTAssertEqual(error.code, .cannotDecodeContentData)
        }
        _ = try await shelf.image(at: url)
        XCTAssertEqual(calls, 2)
    }

    @MainActor
    func testTwoReadersShareOneRequest() async throws {
        let url = try XCTUnwrap(Artwork.collection.first?.imageURL)
        var calls = 0
        let data = sample()
        let shelf = ImageShelf { _ in
            calls += 1
            await Task.yield()
            return data
        }
        async let first = shelf.image(at: url)
        async let second = shelf.image(at: url)
        let (left, right) = try await (first, second)
        XCTAssertTrue(left === right)
        XCTAssertEqual(calls, 1)
    }

    @MainActor
    func testBrokenFileIsReplacedAndNextLaunchWorksOffline() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = try XCTUnwrap(Artwork.collection.first?.imageURL)
        let files = ImageFiles(folder: folder)
        await files.save(Data([1, 2, 3]), for: url)
        let expected = sample()
        let shelf = ImageShelf(files: files) { _ in expected }
        _ = try await shelf.image(at: url)
        let saved = await files.read(url)
        XCTAssertEqual(saved, expected)
        let reopened = ImageShelf(files: ImageFiles(folder: folder)) { _ in
            throw URLError(.notConnectedToInternet)
        }
        let image = try await reopened.image(at: url)
        XCTAssertGreaterThan(image.size.width, 0)
    }

    func testDifferentURLsWithTheSameFilenameStaySeparate() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let files = ImageFiles(folder: folder)
        let first = try XCTUnwrap(URL(string: "https://example.org/a/wave.jpg"))
        let second = try XCTUnwrap(URL(string: "https://example.org/b/wave.jpg"))
        await files.save(Data([1]), for: first)
        await files.save(Data([2]), for: second)
        let original = await files.read(first)
        XCTAssertEqual(original, Data([1]))
    }

    @MainActor
    func testCancellingOneReaderDoesNotCancelTheDownload() async throws {
        let url = try XCTUnwrap(Artwork.collection.first?.imageURL)
        let data = sample()
        var calls = 0
        let shelf = ImageShelf { _ in
            try Task.checkCancellation()
            calls += 1
            return data
        }
        let cell = Task { try await shelf.image(at: url) }
        cell.cancel()
        let detail = try await shelf.image(at: url)
        _ = try? await cell.value
        XCTAssertGreaterThan(detail.size.width, 0)
        XCTAssertEqual(calls, 1)
    }
}
