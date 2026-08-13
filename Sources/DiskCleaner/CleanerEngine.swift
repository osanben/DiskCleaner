import Foundation

enum CleanerEngine {
    static var home: String { NSHomeDirectory() }

    // MARK: - Catalog

    static func makeCatalog() -> [CleanItem] {
        let h = home
        return [
            // —— 安全缓存 ——
            item("user-caches", "用户缓存目录 (~/Library/Caches)", "系统与应用", "\(h)/Library/Caches", .safe,
                 "各应用缓存合集；不会删掉目录本身，只清空内容", defaultSelected: false),
            item("npm", "npm 缓存", "开发工具", "\(h)/.npm", .safe,
                 "npm cache；若遇权限错误请终端执行：sudo chown -R $(whoami) ~/.npm", defaultSelected: true),
            item("yarn-cache", "Yarn 缓存", "开发工具", "\(h)/.yarn/cache", .safe, "Yarn 包缓存", defaultSelected: true),
            item("bun-cache", "Bun 缓存", "开发工具", "\(h)/.bun/install/cache", .safe, "Bun 安装缓存", defaultSelected: true),
            item("pip", "pip 缓存", "开发工具", "\(h)/Library/Caches/pip", .safe, "Python pip 下载缓存", defaultSelected: true),
            item("homebrew", "Homebrew 缓存", "开发工具", "\(h)/Library/Caches/Homebrew", .safe, "brew 下载缓存", defaultSelected: true),
            item("cocoapods", "CocoaPods 缓存", "开发工具", "\(h)/Library/Caches/CocoaPods", .safe, "Pods 缓存", defaultSelected: true),
            item("google-cache", "Google / Chrome 相关缓存", "浏览器", "\(h)/Library/Caches/Google", .safe, "Chrome 等 Google 应用缓存", defaultSelected: true),
            item("chrome-sw", "Chrome Service Worker 缓存", "浏览器",
                 "\(h)/Library/Application Support/Google/Chrome/Default/Service Worker/CacheStorage", .safe,
                 "体积往往很大，清后网页可能需重新加载资源", defaultSelected: true),
            item("chrome-cache", "Chrome 网页缓存", "浏览器",
                 "\(h)/Library/Application Support/Google/Chrome/Default/Cache", .safe, "浏览器磁盘缓存", defaultSelected: true),
            item("chrome-code-cache", "Chrome Code Cache", "浏览器",
                 "\(h)/Library/Application Support/Google/Chrome/Default/Code Cache", .safe, "JS 编译缓存", defaultSelected: true),
            item("vscode-cache", "VS Code Cache", "编辑器", "\(h)/Library/Application Support/Code/Cache", .safe, "", defaultSelected: true),
            item("vscode-cached-data", "VS Code CachedData", "编辑器", "\(h)/Library/Application Support/Code/CachedData", .safe, "", defaultSelected: true),
            item("vscode-vsix", "VS Code 扩展安装包缓存", "编辑器", "\(h)/Library/Application Support/Code/CachedExtensionVSIXs", .safe, "", defaultSelected: true),
            item("cursor-cache", "Cursor Cache", "编辑器", "\(h)/Library/Application Support/Cursor/Cache", .safe, "", defaultSelected: true),
            item("cursor-logs", "Cursor 日志", "编辑器", "\(h)/Library/Application Support/Cursor/logs", .safe, "", defaultSelected: true),
            item("discord-cache", "Discord 缓存", "应用", "\(h)/Library/Application Support/discord/Cache", .safe, "", defaultSelected: true),
            item("slack-cache", "Slack 缓存", "应用", "\(h)/Library/Application Support/Slack/Cache", .safe, "", defaultSelected: true),
            item("playwright", "Playwright 浏览器缓存", "开发工具", "\(h)/Library/Caches/ms-playwright", .safe, "重装浏览器内核即可", defaultSelected: false),
            item("codex-cache", "Codex 缓存", "开发工具", "\(h)/Library/Caches/com.openai.codex", .safe, "", defaultSelected: true),
            item("espressif-cache", "Espressif 缓存", "嵌入式", "\(h)/Library/Caches/Espressif", .safe, "ESP-IDF 相关缓存", defaultSelected: true),
            item("user-logs", "用户日志", "系统", "\(h)/Library/Logs", .safe, "应用日志，可删", defaultSelected: true),
            item("trash", "废纸篓", "系统", "\(h)/.Trash", .safe, "清空废纸篓", defaultSelected: true),
            item("dot-cache", "~/.cache 通用缓存", "开发工具", "\(h)/.cache", .safe, "XDG 风格缓存目录", defaultSelected: true),

            // —— 企业微信（安全缓存）——
            item("wecom-cefcache", "企业微信 CEF 浏览器缓存", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Documents/cefcache", .safe,
                 "内置网页内核缓存，可安全清；建议先完全退出企微", defaultSelected: true),
            item("wecom-profile-caches", "企业微信账号 Caches", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Documents/Profiles", .safe,
                 "清理各企业 Profile 下的 Caches（不含 Messages 聊天）", defaultSelected: true),
            item("wecom-wemail-cache", "企业微信邮箱缓存", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support/WeMail/cache", .safe,
                 "WeMail 附件/头像等缓存", defaultSelected: true),
            item("wecom-wedoc-cache", "企业微信文档缓存", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support/Wedoc/cache", .safe,
                 "微文档缩略图等缓存", defaultSelected: true),
            item("wecom-logs", "企业微信日志", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support/WXWork/Log", .safe,
                 "运行日志，可安全清", defaultSelected: true),
            item("wecom-temp", "企业微信临时文件", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support/WXWork/Temp", .safe,
                 "Temp / tmp 临时目录", defaultSelected: true),
            item("wecom-upgrade-beta", "企业微信旧安装包 UpgradeBeta", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/UpgradeBeta", .safe,
                 "残留升级安装包（如 .dmg），可安全清", defaultSelected: true),
            item("wecom-system-cache", "企业微信系统级 Caches", "企业微信",
                 "\(h)/Library/Caches/com.tencent.WeWorkMac", .safe,
                 "Library/Caches 下的企微目录", defaultSelected: true),
            item("wecom-cef-support", "企业微信 CEF 支持缓存 (WW1688CEF)", "企业微信",
                 "\(h)/Library/Application Support/WW1688CEF", .safe,
                 "CEF 相关支持缓存", defaultSelected: true),
            item("wecom-webkit", "企业微信 WebKit 缓存", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Library/WebKit", .safe,
                 "沙盒内 WebKit 网络/媒体缓存", defaultSelected: true),
            item("wecom-wwmapp", "企业微信 wwmapp 容器缓存", "企业微信",
                 "\(h)/Library/Containers/com.tencent.wwmapp", .safe,
                 "小程序/附属进程容器；清后会重建", defaultSelected: false),

            // —— 谨慎 ——
            item("gradle", "Gradle 缓存", "开发工具", "\(h)/.gradle/caches", .careful, "Android/Java 构建缓存，清后首次构建变慢", defaultSelected: false),
            item("m2", "Maven 本地仓库 (~/.m2)", "开发工具", "\(h)/.m2/repository", .careful, "依赖会重新下载", defaultSelected: false),
            item("xcode-derived", "Xcode DerivedData", "Xcode", "\(h)/Library/Developer/Xcode/DerivedData", .careful, "编译中间产物，可安全删", defaultSelected: true),
            item("xcode-archives", "Xcode Archives", "Xcode", "\(h)/Library/Developer/Xcode/Archives", .careful, "历史打包归档，确认不需要再删", defaultSelected: false),
            item("pub-cache", "Dart/Flutter pub-cache", "开发工具", "\(h)/.pub-cache", .careful, "包会重新下载", defaultSelected: false),
            item("cargo-registry", "Cargo 注册表缓存", "开发工具", "\(h)/.cargo/registry", .careful, "Rust 依赖缓存", defaultSelected: false),
            item("go-mod", "Go module 缓存", "开发工具", "\(h)/go/pkg/mod", .careful, "go 模块缓存", defaultSelected: false),
            item("conda-pkgs", "Miniconda 包缓存", "开发工具", "\(h)/miniconda3/pkgs", .careful, "conda 下载包缓存", defaultSelected: false),
            item("wecom-publishsys", "企业微信 Publishsys 资源包", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Documents/Profiles", .careful,
                 "各企业插件/发布资源，清后会重新下载；不含聊天", defaultSelected: false),
            item("wecom-account-backup", "企业微信账号 Backup", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support/WXWork/Data", .careful,
                 "清理各账号下 Backup 备份目录（保留主 Data）", defaultSelected: false),

            // —— 大项 ——
            item("core-sim", "iOS 模拟器数据 (CoreSimulator)", "Xcode", "\(h)/Library/Developer/CoreSimulator", .large,
                 "体积最大项之一；可用 xcrun simctl delete unavailable 更安全地清理", defaultSelected: false),
            item("ios-device-support", "Xcode iOS DeviceSupport", "Xcode", "\(h)/Library/Developer/Xcode/iOS DeviceSupport", .large,
                 "真机调试符号，连过的旧系统版本可删", defaultSelected: false),
            item("docker-data", "Docker 数据", "容器", "\(h)/Library/Containers/com.docker.docker/Data", .large,
                 "建议优先用 docker system prune；直接删需先退出 Docker", defaultSelected: false),
            item("android-sdk", "Android SDK", "开发工具", "\(h)/Library/Android/sdk", .large, "完整 SDK，删后需重新安装", defaultSelected: false),
            item("rustup-toolchains", "Rustup 工具链", "开发工具", "\(h)/.rustup/toolchains", .large, "会删除已安装的 Rust 工具链", defaultSelected: false),
            item("downloads", "下载文件夹 (仅统计，不默认删)", "文件", "\(h)/Downloads", .large,
                 "默认不勾选；请手动检查后再清", defaultSelected: false),
            item("wecom-messages", "企业微信聊天媒体 Messages1（慎删）", "企业微信",
                 "\(h)/Library/Containers/com.tencent.WeWorkMac/Data/Documents/Profiles", .large,
                 "本地聊天图片/视频等；删除后需重新从服务器拉取，默认禁止勾选", defaultSelected: false),
        ]
    }

    private static func item(
        _ id: String,
        _ name: String,
        _ category: String,
        _ path: String,
        _ safety: CleanSafety,
        _ note: String,
        defaultSelected: Bool
    ) -> CleanItem {
        let targets = resolveTargets(id: id, displayPath: path)
        let exists = !targets.isEmpty || FileManager.default.fileExists(atPath: path)
        return CleanItem(
            id: id,
            name: name,
            category: category,
            path: path,
            safety: safety,
            note: note,
            sizeBytes: 0,
            exists: exists,
            selected: defaultSelected && exists,
            isScanning: exists,
            error: nil
        )
    }

    // MARK: - Multi-path targets (WeCom globs etc.)

    /// Expand catalog id into concrete filesystem paths to measure / clean.
    static func resolveTargets(id: String, displayPath: String) -> [String] {
        let fm = FileManager.default
        let h = home
        let wecomRoot = "\(h)/Library/Containers/com.tencent.WeWorkMac/Data"
        let profilesRoot = "\(wecomRoot)/Documents/Profiles"
        let wxworkData = "\(wecomRoot)/Library/Application Support/WXWork/Data"

        switch id {
        case "wecom-profile-caches":
            return subdirs(of: profilesRoot, named: "Caches")
        case "wecom-publishsys":
            return subdirs(of: profilesRoot, named: "Publishsys")
        case "wecom-messages":
            return subdirs(of: profilesRoot, named: "Messages1")
        case "wecom-account-backup":
            return subdirs(of: wxworkData, named: "Backup")
        case "wecom-temp":
            var paths: [String] = []
            let candidates = [
                "\(wecomRoot)/Library/Application Support/WXWork/Temp",
                "\(wecomRoot)/tmp",
                "\(wecomRoot)/WeDrive/.Temp",
            ]
            for p in candidates where fm.fileExists(atPath: p) {
                paths.append(p)
            }
            // Per-account Emotion/Temp, Avator/Temp
            if let accounts = try? fm.contentsOfDirectory(atPath: wxworkData) {
                for acc in accounts {
                    let base = (wxworkData as NSString).appendingPathComponent(acc)
                    for rel in ["Emotion/Temp", "Avator/Temp", "Cache/File/Temp"] {
                        let p = "\(base)/\(rel)"
                        if fm.fileExists(atPath: p) { paths.append(p) }
                    }
                }
            }
            return paths
        default:
            if fm.fileExists(atPath: displayPath) {
                return [displayPath]
            }
            return []
        }
    }

    private static func subdirs(of root: String, named childName: String) -> [String] {
        let fm = FileManager.default
        guard let children = try? fm.contentsOfDirectory(atPath: root) else { return [] }
        var result: [String] = []
        for name in children {
            let profile = (root as NSString).appendingPathComponent(name)
            let p = (profile as NSString).appendingPathComponent(childName)
            var isDir: ObjCBool = false
            if fm.fileExists(atPath: p, isDirectory: &isDir), isDir.boolValue {
                result.append(p)
            }
        }
        return result
    }

    static func sizeOfItem(_ item: CleanItem) -> (bytes: Int64, error: String?) {
        let targets = resolveTargets(id: item.id, displayPath: item.path)
        if targets.isEmpty {
            return (0, nil)
        }
        var total: Int64 = 0
        var lastError: String?
        for path in targets {
            let r = sizeOfPath(path)
            total += r.bytes
            if let e = r.error { lastError = e }
        }
        return (total, total == 0 ? lastError : nil)
    }

    // MARK: - Disk info

    static func diskInfo() -> DiskInfo {
        let path = NSHomeDirectory() as NSString
        do {
            let values = try URL(fileURLWithPath: path as String)
                .resourceValues(forKeys: [
                    .volumeTotalCapacityKey,
                    .volumeAvailableCapacityForImportantUsageKey,
                    .volumeAvailableCapacityKey
                ])
            let total = Int64(values.volumeTotalCapacity ?? 0)
            let freeImportant = values.volumeAvailableCapacityForImportantUsage.map { Int64($0) }
            let free = freeImportant ?? Int64(values.volumeAvailableCapacity ?? 0)
            return DiskInfo(total: total, free: free, used: max(0, total - free))
        } catch {
            return DiskInfo(total: 0, free: 0, used: 0)
        }
    }

    // MARK: - Size scan

    static func sizeOfPath(_ path: String) -> (bytes: Int64, error: String?) {
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDir) else {
            return (0, nil)
        }

        // Prefer du -sk for speed on large trees
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/du")
        process.arguments = ["-sk", path]
        let out = Pipe()
        let err = Pipe()
        process.standardOutput = out
        process.standardError = err
        do {
            try process.run()
            process.waitUntilExit()
            let data = out.fileHandleForReading.readDataToEndOfFile()
            if let text = String(data: data, encoding: .utf8),
               let first = text.split(whereSeparator: { $0.isWhitespace }).first,
               let kb = Int64(first) {
                return (kb * 1024, nil)
            }
            if process.terminationStatus != 0 {
                return (0, "error.cannot.measure")
            }
            return (0, nil)
        } catch {
            return (0, error.localizedDescription)
        }
    }

    static func scanAll(
        items: [CleanItem],
        onUpdate: @escaping (CleanItem) -> Void
    ) {
        let queue = DispatchQueue(label: "diskcleaner.scan", qos: .userInitiated, attributes: .concurrent)
        let group = DispatchGroup()
        let lock = NSLock()

        for item in items {
            guard item.exists else {
                var copy = item
                copy.isScanning = false
                copy.selected = false
                onUpdate(copy)
                continue
            }
            group.enter()
            queue.async {
                let result = sizeOfItem(item)
                var copy = item
                copy.sizeBytes = result.bytes
                copy.error = result.error
                copy.isScanning = false
                if result.bytes == 0 && result.error == nil {
                    copy.selected = false
                }
                lock.lock()
                onUpdate(copy)
                lock.unlock()
                group.leave()
            }
        }
        group.wait()
    }

    // MARK: - Clean

    /// Dirs we never delete as a unit — only clear children.
    private static var clearContentsOnlyRoots: Set<String> {
        [
            home,
            "\(home)/Library",
            "\(home)/Library/Caches",
            "\(home)/Library/Developer",
            "\(home)/Downloads",
            "\(home)/.npm",
            "\(home)/.cache",
            "\(home)/.gradle",
            "\(home)/.gradle/caches",
            "\(home)/.m2",
            "\(home)/.m2/repository",
            "\(home)/.Trash",
            "\(home)/Library/Logs",
            "\(home)/Library/Containers/com.tencent.WeWorkMac",
            "\(home)/Library/Containers/com.tencent.WeWorkMac/Data",
            "\(home)/Library/Containers/com.tencent.WeWorkMac/Data/Documents",
            "\(home)/Library/Containers/com.tencent.WeWorkMac/Data/Documents/Profiles",
            "\(home)/Library/Containers/com.tencent.WeWorkMac/Data/Library",
            "\(home)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support",
            "\(home)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support/WXWork",
            "\(home)/Library/Containers/com.tencent.WeWorkMac/Data/Library/Application Support/WXWork/Data",
            "/Users",
            "/"
        ]
    }

    /// Clear a directory's children (best-effort). Returns (freed-ish bytes estimate via before/after).
    @discardableResult
    private static func clearDirectoryContents(_ path: String, skipNames: Set<String> = []) throws -> (removed: Int, failed: [String]) {
        let fm = FileManager.default
        let contents = try fm.contentsOfDirectory(atPath: path)
        var removed = 0
        var failed: [String] = []
        for name in contents {
            if skipNames.contains(name) { continue }
            if path.hasSuffix("/Library/Caches") {
                let skip = ["CloudKit", "com.apple.HomeKit", "FamilyCircle", "com.apple.findmy.imagecache"]
                if skip.contains(name) { continue }
            }
            let child = (path as NSString).appendingPathComponent(name)
            do {
                try removeRecursivelyBestEffort(child)
                removed += 1
            } catch {
                failed.append("\(name): \(error.localizedDescription)")
            }
        }
        return (removed, failed)
    }

    /// Remove file/dir; if full remove fails (e.g. root-owned child), clear children first then retry.
    private static func removeRecursivelyBestEffort(_ path: String) throws {
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDir) else { return }

        do {
            try fm.removeItem(atPath: path)
            return
        } catch {
            // Fall through: try clearing contents if directory
            guard isDir.boolValue else { throw error }
        }

        // Best-effort clear children (skip unreadable/root-owned)
        if let enumerator = fm.enumerator(atPath: path) {
            // Collect deepest paths first for deletion
            var all: [String] = []
            while let rel = enumerator.nextObject() as? String {
                all.append((path as NSString).appendingPathComponent(rel))
            }
            for child in all.reversed() {
                try? fm.removeItem(atPath: child)
            }
        }
        // Try remove residual empty dirs / remaining files at top level
        if let contents = try? fm.contentsOfDirectory(atPath: path) {
            for name in contents {
                try? fm.removeItem(atPath: (path as NSString).appendingPathComponent(name))
            }
        }
        // Final attempt to remove the directory itself if empty enough
        try? fm.removeItem(atPath: path)
        if fm.fileExists(atPath: path) {
            // Leave the shell dir; content should be mostly gone
            if let left = try? fm.contentsOfDirectory(atPath: path), !left.isEmpty {
                let sample = left.prefix(3).joined(separator: ", ")
                throw NSError(
                    domain: "DiskCleaner",
                    code: 1,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "部分文件无权限删除（常见于 root 属主）。请在终端执行：sudo chown -R $(whoami) \"\(path)\" 后重试。残留示例：\(sample)"
                    ]
                )
            }
        }
    }

    /// Clears contents of a directory (or deletes a file). Keeps the top-level folder when possible.
    static func cleanPath(_ path: String) throws -> Int64 {
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDir) else {
            return 0
        }

        let before = sizeOfPath(path).bytes

        if isDir.boolValue {
            let keepRoot = clearContentsOnlyRoots.contains(path)
                || path == "\(home)/Library/Caches"
                || path == "\(home)/.npm"

            if keepRoot {
                let result = try clearDirectoryContents(path)
                if result.removed == 0, !result.failed.isEmpty {
                    throw NSError(
                        domain: "DiskCleaner",
                        code: 1,
                        userInfo: [
                            NSLocalizedDescriptionKey: result.failed.prefix(2).joined(separator: "；")
                                + "。若含 root 文件，执行：sudo chown -R $(whoami) \"\(path)\""
                        ]
                    )
                }
            } else {
                try removeRecursivelyBestEffort(path)
                // Recreate empty dir for known cache roots that apps expect
                let shouldRecreate =
                    path.hasPrefix("\(home)/.npm")
                    || path.hasPrefix("\(home)/.cache")
                    || path.hasPrefix("\(home)/.gradle")
                    || path.hasPrefix("\(home)/Library/Caches/")
                    || path.hasPrefix("\(home)/Library/Logs")
                    || path.hasPrefix("\(home)/Library/Application Support/")
                    || path.hasPrefix("\(home)/Library/Containers/com.tencent.WeWorkMac/")
                    || path.contains("/Cache")
                    || path.hasSuffix("/caches")
                    || path.hasSuffix("/Cache")
                    || path.hasSuffix("/Caches")
                    || path.hasSuffix("/logs")
                    || path.hasSuffix("/Log")
                    || path.hasSuffix("/Temp")
                    || path.hasSuffix("/tmp")
                    || path.hasSuffix("/CachedData")
                    || path.hasSuffix("/CacheStorage")
                    || path.hasSuffix("/Code Cache")
                    || path.hasSuffix("/cefcache")
                    || path.hasSuffix("/Publishsys")
                    || path.hasSuffix("/Messages1")
                    || path.hasSuffix("/Backup")
                    || path.hasSuffix("/WebKit")
                    || path.hasSuffix("/UpgradeBeta")
                if shouldRecreate {
                    try? fm.createDirectory(atPath: path, withIntermediateDirectories: true)
                }
            }
        } else {
            try fm.removeItem(atPath: path)
        }

        let after = sizeOfPath(path).bytes
        return max(0, before - after)
    }

    /// Prefer official npm cache clean when available.
    private static func cleanNpmCachePreferOfficial() -> (ok: Bool, message: String?) {
        let npm = findExecutable(["npm"]) ?? "/usr/local/bin/npm"
        guard FileManager.default.isExecutableFile(atPath: npm)
                || FileManager.default.fileExists(atPath: npm) else {
            // try PATH via /bin/zsh
            return runShell("npm cache clean --force")
        }
        return runProcess(npm, args: ["cache", "clean", "--force"])
    }

    private static func findExecutable(_ names: [String]) -> String? {
        let pathEnv = ProcessInfo.processInfo.environment["PATH"] ?? "/usr/local/bin:/usr/bin:/bin:/opt/homebrew/bin"
        for dir in pathEnv.split(separator: ":") {
            for name in names {
                let p = "\(dir)/\(name)"
                if FileManager.default.isExecutableFile(atPath: p) { return p }
            }
        }
        // common locations
        for p in ["/opt/homebrew/bin/npm", "/usr/local/bin/npm", "\(home)/.nvm/versions/node"] {
            if p.hasSuffix("node") { continue }
            if FileManager.default.isExecutableFile(atPath: p) { return p }
        }
        // nvm latest npm
        let nvmRoot = "\(home)/.nvm/versions/node"
        if let vers = try? FileManager.default.contentsOfDirectory(atPath: nvmRoot) {
            for v in vers.sorted().reversed() {
                let p = "\(nvmRoot)/\(v)/bin/npm"
                if FileManager.default.isExecutableFile(atPath: p) { return p }
            }
        }
        return nil
    }

    private static func runShell(_ command: String) -> (ok: Bool, message: String?) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/zsh")
        p.arguments = ["-lc", command]
        let out = Pipe()
        let err = Pipe()
        p.standardOutput = out
        p.standardError = err
        do {
            try p.run()
            p.waitUntilExit()
            let errText = String(data: err.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
            if p.terminationStatus == 0 { return (true, nil) }
            return (false, errText.isEmpty ? "exit \(p.terminationStatus)" : errText)
        } catch {
            return (false, error.localizedDescription)
        }
    }

    private static func runProcess(_ exe: String, args: [String]) -> (ok: Bool, message: String?) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: exe)
        p.arguments = args
        // Ensure nvm node works
        var env = ProcessInfo.processInfo.environment
        if let path = env["PATH"], !path.contains("nvm") {
            env["PATH"] = "\(home)/.nvm/versions/node/default/bin:/opt/homebrew/bin:/usr/local/bin:" + path
        }
        p.environment = env
        let out = Pipe()
        let err = Pipe()
        p.standardOutput = out
        p.standardError = err
        do {
            try p.run()
            p.waitUntilExit()
            let errText = String(data: err.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
            if p.terminationStatus == 0 { return (true, nil) }
            return (false, errText.isEmpty ? "exit \(p.terminationStatus)" : errText.trimmingCharacters(in: .whitespacesAndNewlines))
        } catch {
            return (false, error.localizedDescription)
        }
    }

    static func cleanItem(_ item: CleanItem) throws -> Int64 {
        // npm: try official cleaner first (handles most of _cacache), then clear remaining
        if item.id == "npm" {
            let before = sizeOfItem(item).bytes
            _ = cleanNpmCachePreferOfficial()
            // Still clear directory contents (node-sass, _npx residue, etc.)
            let targets = resolveTargets(id: item.id, displayPath: item.path)
            var partialError: Error?
            for path in targets {
                do {
                    _ = try cleanPath(path)
                } catch {
                    partialError = error
                }
            }
            let after = sizeOfItem(item).bytes
            let freed = max(0, before - after)
            if freed == 0 {
                if let partialError { throw partialError }
                if after > 0 {
                    throw NSError(
                        domain: "DiskCleaner",
                        code: 1,
                        userInfo: [
                            NSLocalizedDescriptionKey:
                                "无法删除 ~/.npm 内部分文件（常见原因：文件属主是 root）。"
                                + "请在「终端」执行：sudo chown -R $(whoami) ~/.npm  后重试。"
                        ]
                    )
                }
            }
            return freed
        }

        let targets = resolveTargets(id: item.id, displayPath: item.path)
        var freed: Int64 = 0
        var lastError: Error?
        for path in targets {
            do {
                freed += try cleanPath(path)
            } catch {
                lastError = error
            }
        }
        if freed == 0, let lastError { throw lastError }
        return freed
    }

    static func cleanSelected(_ items: [CleanItem], language: AppLanguage = .system) -> CleanResult {
        var freed: Int64 = 0
        var ok = 0
        var fail = 0
        var messages: [String] = []

        for item in items where item.selected && item.exists {
            // Extra guard for downloads
            if item.id == "downloads" {
                messages.append(L10n.format("clean.skip.downloads", language: language))
                fail += 1
                continue
            }
            do {
                let gained = try cleanItem(item)
                freed += gained
                ok += 1
                messages.append(L10n.format(
                    "clean.item.success",
                    language: language,
                    L10n.catalog(item.name, language: language),
                    ByteCountFormatter.string(fromByteCount: gained, countStyle: .file)
                ))
            } catch {
                fail += 1
                messages.append(L10n.format(
                    "clean.item.failure",
                    language: language,
                    L10n.catalog(item.name, language: language),
                    error.localizedDescription
                ))
            }
        }
        return CleanResult(freedBytes: freed, successCount: ok, failCount: fail, messages: messages)
    }

    /// Safer simulator cleanup helper command text
    static var simulatorCleanupHint: String {
        "xcrun simctl delete unavailable"
    }
}
