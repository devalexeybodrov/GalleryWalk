import Foundation

enum Museum {
    static func download(_ url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200,
              http.mimeType?.hasPrefix("image/") == true
        else {
            throw URLError(.badServerResponse)
        }
        return data
    }
}
