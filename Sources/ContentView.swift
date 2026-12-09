import SwiftUI

struct ContentView: View {
    @EnvironmentObject var player: AudioPlayer
    @State private var keyword = ""
    @State private var songs: [Song] = []
    @State private var isSearching = false
    @State private var searchError: String?
    @State private var showingSheet = false
    @State private var tab = 0

    private let source = ITunesSource()

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                discoverView
                    .navigationTitle("洛雪音乐")
            }
            .tabItem { Label("发现", systemImage: "magnifyingglass") }
            .tag(0)

            NavigationStack {
                favoritesView
                    .navigationTitle("收藏")
            }
            .tabItem { Label("收藏", systemImage: "heart") }
            .tag(1)

            NavigationStack {
                aboutView
                    .navigationTitle("关于")
            }
            .tabItem { Label("关于", systemImage: "info.circle") }
            .tag(2)
        }
        .safeAreaInset(edge: .bottom) {
            if player.currentSong != nil { miniPlayer }
        }
        .sheet(isPresented: $showingSheet) { playerSheet }
    }

    // MARK: - 发现页
    private var discoverView: some View {
        VStack(spacing: 12) {
            HStack {
                TextField("搜索歌曲、歌手...", text: $keyword)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit { Task { await doSearch() } }
                Button("搜索") { Task { await doSearch() } }
                    .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)

            Text("音源：\(source.name) · \(source.sourceDescription)")
                .font(.caption)
                .foregroundStyle(.secondary)

            if isSearching {
                ProgressView("搜索中...")
                Spacer()
            } else if let err = searchError {
                ContentUnavailableView("搜索失败", systemImage: "wifi.exclamationmark", description: Text(err))
            } else if songs.isEmpty {
                ContentUnavailableView {
                    Label("洛雪音乐", systemImage: "music.note")
                } description: {
                    Text("搜索歌曲，点击即可播放\n内置音源为 iTunes 官方 30 秒预览片段")
                }
            } else {
                List(songs) { song in
                    songRow(song)
                }
                .listStyle(.plain)
            }
        }
    }

    // MARK: - 收藏页
    private var favoritesView: some View {
        Group {
            if player.favorites.isEmpty {
                ContentUnavailableView {
                    Label("暂无收藏", systemImage: "heart")
                } description: {
                    Text("点击歌曲右侧的 ♡ 即可收藏")
                }
            } else {
                List(player.favorites) { song in
                    songRow(song)
                }
                .listStyle(.plain)
            }
        }
    }

    // MARK: - 歌曲行
    private func songRow(_ song: Song) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: song.cover) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(song.title).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                Text("\(song.artist)\(song.album.isEmpty ? "" : " · " + song.album)")
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            .contentShape(Rectangle())
            .onTapGesture { player.play(song) }

            Spacer()

            Button {
                player.toggleFavorite(song)
            } label: {
                Image(systemName: player.isFavorite(song) ? "heart.fill" : "heart")
                    .foregroundStyle(player.isFavorite(song) ? .red : .secondary)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
    }

    // MARK: - 迷你播放器
    private var miniPlayer: some View {
        HStack(spacing: 12) {
            if let song = player.currentSong {
                AsyncImage(url: song.cover) { image in
                    image.resizable().scaledToFill()
                } placeholder: { Color.gray.opacity(0.2) }
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 6))

                VStack(alignment: .leading) {
                    Text(song.title).font(.system(size: 14, weight: .semibold)).lineLimit(1)
                    Text(song.artist).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                .contentShape(Rectangle())
                .onTapGesture { showingSheet = true }

                Spacer()

                Button { player.togglePlay() } label: {
                    Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title2)
                }
                Button { player.next() } label: {
                    Image(systemName: "forward.fill")
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.regularMaterial)
    }

    // MARK: - 播放详情页
    private var playerSheet: some View {
        VStack(spacing: 24) {
            if let song = player.currentSong {
                HStack {
                    Button { showingSheet = false } label: {
                        Image(systemName: "chevron.down").font(.title2)
                    }
                    Spacer()
                    Text("正在播放").foregroundStyle(.secondary)
                    Spacer()
                    Button { player.toggleFavorite(song) } label: {
                        Image(systemName: player.isFavorite(song) ? "heart.fill" : "heart")
                            .foregroundStyle(player.isFavorite(song) ? .red : .primary)
                    }
                }
                .padding()

                AsyncImage(url: song.cover) { image in
                    image.resizable().scaledToFit()
                } placeholder: { Color.gray.opacity(0.2) }
                .frame(width: 280, height: 280)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(radius: 12)

                VStack(spacing: 6) {
                    Text(song.title).font(.title2).fontWeight(.bold)
                    Text(song.artist).foregroundStyle(.secondary)
                }

                HStack(spacing: 50) {
                    Button { player.previous() } label: {
                        Image(systemName: "backward.fill").font(.title)
                    }
                    Button { player.togglePlay() } label: {
                        Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.red)
                    }
                    Button { player.next() } label: {
                        Image(systemName: "forward.fill").font(.title)
                    }
                }

                Text("iTunes 官方预览 · 30 秒试听 · 如喜欢请购买正版")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
        }
        .padding()
    }

    // MARK: - 关于页
    private var aboutView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Label("洛雪音乐 · iOS 原生版", systemImage: "music.note")
                    .font(.title2).fontWeight(.bold)
                Text("这是一个原生 SwiftUI 音乐播放器，通过 GitHub Actions 自动编译。")
                Divider()
                Text("功能：在线搜索、播放、收藏、后台播放。")
                Text("内置音源：iTunes Search API（官方 30 秒预览片段）。")
                Divider()
                Text("⚠️ 本项目仅供技术学习。音乐版权归权利人所有，请使用合法音源并支持正版。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - 搜索
    private func doSearch() async {
        let kw = keyword.trimmingCharacters(in: .whitespaces)
        guard !kw.isEmpty else { return }
        isSearching = true
        searchError = nil
        defer { isSearching = false }
        do {
            songs = try await source.search(kw)
        } catch {
            searchError = error.localizedDescription
        }
    }
}
