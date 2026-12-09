import Foundation

/// 内置音源：iTunes Search API（官方、合法、30 秒预览片段）
struct ITunesSource: MusicSource {
    let id = "itunes"
    let name = "iTunes 官方预览"
    let sourceDescription = "Apple 官方接口 · 30 秒合法试听片段"

    func search(_ keyword: String) async throws -> [Song] {
        guard let encoded = keyword.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://itunes.apple.com/search?term=\(encoded)&media=music&limit=40&country=US") else {
            throw SearchError.badURL
        }

        let data: Data
        do {
            (data, _) = try await URLSession.shared.data(from: url)
        } catch {
            throw SearchError.network(error.localizedDescription)
        }

        do {
            let decoded = try JSONDecoder().decode(ITunesResponse.self, from: data)
            return decoded.results
                .filter { $0.kind == "song" && $0.previewUrl != nil }
                .map { track in
                    Song(
                        id: String(track.trackId),
                        title: track.trackName,
                        artist: track.artistName,
                        album: track.collectionName ?? "",
                        coverURL: (track.artworkUrl100 ?? "").replacingOccurrences(of: "100x100bb", with: "400x400bb"),
                        audioURL: track.previewUrl ?? "",
                        source: "iTunes"
                    )
                }
        } catch {
            throw SearchError.parse
        }
    }
}

private struct ITunesResponse: Codable {
    let resultCount: Int
    let results: [ITunesTrack]
}

private struct ITunesTrack: Codable {
    let trackId: Int
    let trackName: String
    let artistName: String
    let collectionName: String?
    let artworkUrl100: String?
    let previewUrl: String?
    let kind: String?
}
