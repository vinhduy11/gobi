import AppKit
import GobiClient
import GobiModel

/// `.gobi/settings.json` of one open project, shared by everything that reads or writes a project setting. The first time a project is
/// opened the file is made from what the app had stored for it (toolchain, active environment) and from the current app-wide theme and
/// editor settings, so opening an older project changes nothing. A file that exists but cannot be read is never overwritten.
final class ProjectConfigStore {
    private static var open: [String: ProjectConfigStore] = [:]

    static func shared(for root: URL) -> ProjectConfigStore {
        let key = root.standardizedFileURL.path
        if let store = open[key] { return store }
        let store = ProjectConfigStore(root: root)
        open[key] = store
        return store
    }

    let root: URL
    private(set) var config: ProjectConfig
    private var writable = true

    private var fileURL: URL { root.appendingPathComponent(ProjectConfig.relativePath) }

    private init(root: URL) {
        self.root = root
        if let text = try? String(contentsOf: root.appendingPathComponent(ProjectConfig.relativePath), encoding: .utf8) {
            if let existing = ProjectConfig.decode(text) { config = existing } else { config = Self.seed(root: root); writable = false; AppLog.shared.logWarn("\(ProjectConfig.relativePath) cannot be read: it is left as it is") }
        } else {
            config = Self.seed(root: root)
            save()
        }
    }

    private static func seed(root: URL) -> ProjectConfig {
        var config = ProjectConfig()
        let defaults = UserDefaults.standard
        config.theme = AppPreferences.storedTheme.encoded()
        config.editor = EditorPreferences.stored.encoded()
        config.toolchain = defaults.string(forKey: "gobi.toolchain." + root.path)
        config.activeEnvironment = defaults.string(forKey: "gobi.activeEnvironment." + root.path)
        return config
    }

    func update(_ change: (inout ProjectConfig) -> Void) {
        var updated = config
        change(&updated)
        guard updated != config else { return }
        config = updated
        save()
    }

    private func save() {
        guard writable else { return }
        do {
            let folder = fileURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let ignore = folder.appendingPathComponent(".gitignore")
            if !FileManager.default.fileExists(atPath: ignore.path) { try ProjectConfig.ignoreFileText.write(to: ignore, atomically: true, encoding: .utf8) }
            try config.encoded().write(to: fileURL, atomically: true, encoding: .utf8)
        } catch {
            AppLog.shared.logWarn("cannot write \(ProjectConfig.relativePath): \(error.localizedDescription)")
        }
    }
}

/// Which project's settings are in force: the project whose window was key last. Without one the app-wide settings apply.
enum ProjectScope {
    private(set) static var current: ProjectConfigStore?

    static func activate(_ store: ProjectConfigStore?) {
        guard current !== store else { return }
        current = store
        ThemeController.apply()
        NotificationCenter.default.post(name: EditorPreferences.didChange, object: nil)
    }

    /// A closing project gives the scope back, unless another project has taken it already.
    static func release(_ store: ProjectConfigStore) { if current === store { activate(nil) } }
}
