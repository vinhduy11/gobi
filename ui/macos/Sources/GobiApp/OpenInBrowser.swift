import AppKit
import GobiModel

/// "Open in Browser" for an HTML file: a submenu of the browsers installed on this machine (the default one first).
enum OpenInBrowser {
    private final class Opener: NSObject {
        let file: URL
        let app: URL?
        init(file: URL, app: URL?) { self.file = file; self.app = app }

        @objc func open() {
            guard let app else { NSWorkspace.shared.open(file); return }
            NSWorkspace.shared.open([file], withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration())
        }
    }

    static func isHTML(_ url: URL) -> Bool { FileKind.classify(name: url.lastPathComponent, isDirectory: false) == .html }

    /// The apps that open web addresses, the default browser first and the rest by name.
    static func installedBrowsers() -> [URL] {
        let web = URL(string: "https://example.com")!
        let all = NSWorkspace.shared.urlsForApplications(toOpen: web)
        let first = NSWorkspace.shared.urlForApplication(toOpen: web)
        return all.filter { $0 != first }.sorted { name($0) < name($1) }.map { $0 }.withFirst(first)
    }

    private static func name(_ app: URL) -> String { FileManager.default.displayName(atPath: app.path).replacingOccurrences(of: ".app", with: "") }

    /// Puts "Open in Browser" at the top of `menu` when `url` is an HTML file and a browser is installed.
    static func add(to menu: NSMenu, for url: URL) {
        guard isHTML(url) else { return }
        let browsers = installedBrowsers()
        guard !browsers.isEmpty else { return }
        let submenu = NSMenu(title: "Open in Browser")
        for (index, app) in browsers.enumerated() {
            let opener = Opener(file: url, app: app)
            let item = NSMenuItem(title: name(app) + (index == 0 ? " (default)" : ""), action: #selector(Opener.open), keyEquivalent: "")
            item.target = opener
            item.representedObject = opener   // the menu item holds its target only weakly
            let icon = NSWorkspace.shared.icon(forFile: app.path)
            icon.size = NSSize(width: 16, height: 16)
            item.image = icon
            submenu.addItem(item)
        }
        let parent = NSMenuItem(title: "Open in Browser", action: nil, keyEquivalent: "")
        parent.image = NSImage(systemSymbolName: "safari", accessibilityDescription: "Open in Browser")
        parent.submenu = submenu
        menu.insertItem(.separator(), at: 0)
        menu.insertItem(parent, at: 0)
    }
}

private extension Array where Element == URL {
    func withFirst(_ first: URL?) -> [URL] { first.map { [$0] + self } ?? self }
}
