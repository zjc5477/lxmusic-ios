# 洛雪音乐 · iOS 原生版（GitHub Actions 自动编译）

一个原生 SwiftUI 音乐播放器，通过 GitHub Actions 在云端 macOS 上自动编译出 IPA。
**无需本地 Mac，无需 Xcode，无需签名证书即可出包**（出的是未签名 IPA）。

## 功能

- 在线搜索歌曲（iTunes 官方接口，30 秒合法预览片段）
- 播放 / 暂停 / 上一首 / 下一首
- 后台播放、锁屏控制
- 收藏（本地持久化）
- 深色模式（跟随系统）

## 一、上传代码到 GitHub

在项目目录 `music-ios/` 下执行：

```bash
cd music-ios

# 1. 初始化 git
git init

# 2. 添加所有文件
git add .

# 3. 提交
git commit -m "初始提交：洛雪音乐 iOS 原生版"

# 4. 在 GitHub 网页上先创建一个空仓库（例如叫 lxmusic-ios），
#    创建时不要勾选 README / .gitignore / license（保持空仓库）
#    然后关联远程仓库并推送：
git remote add origin https://github.com/你的用户名/lxmusic-ios.git
git branch -M main
git push -u origin main
```

推送后打开你的仓库页面 → **Actions** 标签，就能看到名为 "Build iOS IPA" 的工作流正在运行。

> 如果你的仓库是**私有**的，GitHub Actions 免费额度有限（每月 2000 分钟）；公开仓库免费且不限（在合理范围内）。

## 二、下载编译好的 IPA

1. 等 Actions 跑完（通常 3-8 分钟，首次会慢些）
2. 点进这次运行记录，滑到最底部 **Artifacts** 区域
3. 下载 **LXMusic-unsigned-IPA**（ZIP 包，解压得到 `LXMusic-unsigned.ipa`）

也可以本地安装 `gh` 命令行后用 `gh run download` 拉取。

## 三、把 IPA 装到 iPhone（关键：签名）

⚠️ 编译出来的 IPA 是**未签名**的，iOS 不允许直接安装未签名 App。必须选一种方式：

### 方式 A：TrollStore（巨魔，推荐，永久有效）
- 适合 iOS 14.0 - 16.6.1 / 17.0 部分版本
- 安装 TrollStore 后，直接把 IPA 用「分享 → TrollStore」安装，**永久不用重签**
- 缺点：需要设备系统版本在支持范围内

### 方式 B：免费 Apple ID 自签（7 天有效）
- 用 **爱思助手**（Windows/Mac）、**Sideloadly** 或 **AltStore**
- 用你的 Apple ID 签名后安装到手机
- 缺点：**7 天过期**，到期要重签

### 方式 C：付费开发者账号（$99/年，最稳定）
- 加入 Apple Developer Program，在 GitHub Actions 里配置证书和描述文件签名
- 可以上架 App Store 或 TestFlight，安装最省事
- 这是唯一能长期稳定分发的方式

> 本项目默认只产出未签名 IPA。方式 A/B 不需要付费账号即可安装。

## 四、常见问题

- **Actions 报错编译失败**：看 Actions 日志，把报错贴给我。
- **下载不了 Artifact**：需要登录 GitHub；私有仓库需确认账号有权限。
- **安装后打开闪退**：请先确认签名方式正确；未签名 IPA 直接装会失败。
- **搜索不到中文歌曲**：iTunes 接口用 `country=US`，中文曲库有限；可以在 `ITunesSource.swift` 里把 `country=US` 改成 `country=CN` 试试。

## 五、目录结构

```
music-ios/
├── .github/workflows/build.yml   GitHub Actions 编译流程
├── project.yml                   XcodeGen 项目描述
├── Sources/
│   ├── LXMusicApp.swift          应用入口
│   ├── ContentView.swift         SwiftUI 界面
│   ├── Models.swift              数据模型与音源协议
│   ├── ITunesSource.swift        内置 iTunes 音源
│   └── AudioPlayer.swift         播放器与收藏
└── README.md
```

## 合规声明

本项目仅供技术学习，演示 iOS 应用的云端编译流程。
内置音源仅返回 iTunes 官方 30 秒预览片段，不分发完整歌曲。
音乐版权归各平台与创作者所有，请支持正版。

---

"重新触发编译"
