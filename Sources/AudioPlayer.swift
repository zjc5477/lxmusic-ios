import Foundation
import AVFoundation
import Combine

/// 播放器：管理播放状态、队列、收藏（持久化到 UserDefaults）
final class AudioPlayer: ObservableObject {
    @Published var currentSong: Song?
    @Published var isPlaying = false
    @Published var queue: [Song] = []
    @Published var favorites: [Song] = []
    @Published var errorMessage: String?

    private var player: AVPlayer?
    private let favKey = "lx_favorites"

    init() {
        loadFavorites()
        // 允许后台播放
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func play(_ song: Song) {
        guard let url = song.audio else {
            errorMessage = "该歌曲没有可播放地址"
            return
        }
        player?.pause()
        player = AVPlayer(url: url)
        player?.play()
        currentSong = song
        isPlaying = true
        if !queue.contains(song) { queue.append(song) }
    }

    func togglePlay() {
        guard let player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func next() {
        guard let cur = currentSong,
              let idx = queue.firstIndex(of: cur),
              idx + 1 < queue.count else { return }
        play(queue[idx + 1])
    }

    func previous() {
        guard let cur = currentSong,
              let idx = queue.firstIndex(of: cur),
              idx > 0 else { return }
        play(queue[idx - 1])
    }

    func toggleFavorite(_ song: Song) {
        if let idx = favorites.firstIndex(of: song) {
            favorites.remove(at: idx)
        } else {
            favorites.insert(song, at: 0)
        }
        saveFavorites()
    }

    func isFavorite(_ song: Song) -> Bool {
        favorites.contains(song)
    }

    private func loadFavorites() {
        guard let data = UserDefaults.standard.data(forKey: favKey),
              let arr = try? JSONDecoder().decode([Song].self, from: data) else { return }
        favorites = arr
    }

    private func saveFavorites() {
        guard let data = try? JSONEncoder().encode(favorites) else { return }
        UserDefaults.standard.set(data, forKey: favKey)
    }
}
