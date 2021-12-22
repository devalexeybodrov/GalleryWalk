import Foundation

struct Artwork: Equatable {
    let title: String
    let artist: String
    let year: String
    let path: String

    var imageURL: URL? {
        URL(string: "https://images.metmuseum.org/CRDImages/" + path)
    }

    static let collection = [
        Artwork(title: "Wheat Field with Cypresses", artist: "Vincent van Gogh",
                year: "1889", path: "ep/web-large/DP-42549-001.jpg"),
        Artwork(title: "The Great Wave", artist: "Katsushika Hokusai",
                year: "ca. 1830–32", path: "as/web-large/DP130155.jpg"),
        Artwork(title: "Venice, from the Porch of Madonna della Salute", artist: "J. M. W. Turner",
                year: "ca. 1835", path: "ep/web-large/DP169568.jpg")
    ]
}
