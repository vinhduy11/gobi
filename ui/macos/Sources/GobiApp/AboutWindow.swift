import AppKit
import GobiClient
import GobiEditor
import GobiModel

/// About Gobi: the app icon, name and version, the build and platform, links to the logs and the update check, and the licence.
final class AboutWindowController: NSWindowController, NSWindowDelegate {
    static var shared: AboutWindowController?

    static func show() {
        let controller = shared ?? AboutWindowController()
        shared = controller
        controller.window?.center()
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
    }

    private let version = GobiClientVersion.current
    private let summary: [String]

    private init() {
        var uts = utsname(); uname(&uts)
        let machine = withUnsafePointer(to: &uts.machine) { $0.withMemoryRebound(to: CChar.self, capacity: 256) { String(cString: $0) } }
        let system = ProcessInfo.processInfo.operatingSystemVersion
        summary = [
            "Gobi " + GobiClientVersion.current,
            AppVersion.buildLine(version: GobiClientVersion.current, build: GobiClientVersion.build, commit: GobiClientVersion.commit),
            "Platform: macOS \(system.majorVersion).\(system.minorVersion) \(machine)",
            "Logs: " + (AppLog.directory as NSString).abbreviatingWithTildeInPath,
        ]
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 520, height: 380), styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.backgroundColor = ThemeColors.windowBackground
        super.init(window: window)
        window.delegate = self
        window.contentView = makeContent()
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    func windowWillClose(_ notification: Notification) { AboutWindowController.shared = nil }

    private func label(_ text: String, size: CGFloat = 15, weight: NSFont.Weight = .regular, secondary: Bool = false) -> NSTextField {
        let field = NSTextField(labelWithString: text)
        field.font = NSFont.systemFont(ofSize: size, weight: weight)
        field.textColor = secondary ? ThemeColors.uiSecondaryText : ThemeColors.uiText
        field.lineBreakMode = .byTruncatingMiddle
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    private func link(_ title: String, _ action: Selector) -> NSButton {
        let button = NSButton(title: "", target: self, action: action)
        button.isBordered = false
        button.attributedTitle = NSAttributedString(string: title, attributes: [.font: NSFont.systemFont(ofSize: 15), .foregroundColor: ThemeColors.accent])
        return button
    }

    private func makeContent() -> NSView {
        let icon = NSImageView(image: NSApp.applicationIconImage)
        icon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([icon.widthAnchor.constraint(equalToConstant: 104), icon.heightAnchor.constraint(equalToConstant: 104)])

        let details = NSStackView(views: [
            label(summary[0], size: 22, weight: .semibold),
            label(summary[1]),
            label("A Go IDE for macOS, built on the official Go toolchain"),
            label(" ", size: 8),
            label(summary[2]),
            label(summary[3]),
            NSStackView(views: [link("Release Notes", #selector(openReleases)), link("Check for Updates", #selector(checkForUpdates))]),
            NSStackView(views: [link("Show Log in Finder", #selector(showLogs))]),
            label(" ", size: 8),
            label("Copyright © 2026 Gobi contributors", size: 13, secondary: true),
            label("Licensed under the GNU General Public License v3.0", size: 13, secondary: true),
        ])
        details.orientation = .vertical
        details.alignment = .leading
        details.spacing = 6
        details.setCustomSpacing(14, after: details.views[6])

        let top = NSStackView(views: [icon, details])
        top.alignment = .top
        top.spacing = 28

        let copy = NSButton(image: NSImage(systemSymbolName: "doc.on.doc", accessibilityDescription: "Copy version information")!, target: self, action: #selector(copyInfo))
        copy.isBordered = false
        copy.contentTintColor = ThemeColors.icon
        copy.toolTip = "Copy version information"
        let close = NSButton(title: "Close", target: self, action: #selector(closeWindow))
        close.bezelStyle = .rounded
        close.keyEquivalent = "\r"
        let bottom = NSStackView(views: [copy, NSView(), close])

        let content = NSView()
        for view in [top, bottom] { view.translatesAutoresizingMaskIntoConstraints = false; content.addSubview(view) }
        NSLayoutConstraint.activate([
            top.topAnchor.constraint(equalTo: content.topAnchor, constant: 40), top.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 36),
            top.trailingAnchor.constraint(lessThanOrEqualTo: content.trailingAnchor, constant: -36),
            bottom.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24), bottom.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -24),
            bottom.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -20), bottom.topAnchor.constraint(greaterThanOrEqualTo: top.bottomAnchor, constant: 16),
        ])
        return content
    }

    @objc private func closeWindow() { window?.performClose(nil) }
    @objc private func copyInfo() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(summary.joined(separator: "\n"), forType: .string)
    }
    @objc private func showLogs() { LogSupport.revealLogs() }
    @objc private func checkForUpdates() { (NSApp.delegate as? AppDelegate)?.checkForUpdates(nil) }
    @objc private func openReleases() { NSWorkspace.shared.open(URL(string: "https://github.com/vinhduy11/gobi/releases")!) }
}
