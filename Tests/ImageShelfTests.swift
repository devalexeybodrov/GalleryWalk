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
}
