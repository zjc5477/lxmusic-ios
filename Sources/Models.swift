import Foundation

/// 歌曲模型（与 PWA 版音源接口保持一致）
struct Song: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let artist: String
    let album: String
    let coverURL: String
    let audioURL: String
    let source: String

    var cover: URL? { URL(string: coverURL) }
    var audio: URL? { URL(string: audioURL) }
}

/// 音源插件协议 —— 自定义音源实现它即可
protocol MusicSource {
    var id: String { get }
    var name: String { get }
    var sourceDescription: String { get }
    func search(_ keyword: String) async throws -> [Song]
}

/// 搜索错误
enum SearchError: LocalizedError {
    case badURL
    case network(String)
    case parse

    var errorDescription: String? {
        switch self {
        case .badURL: return "无效的请求地址"
        case .network(let m): return "网络错误：\(m)"
        case .parse: return "数据解析失败"
        }
    }
}
