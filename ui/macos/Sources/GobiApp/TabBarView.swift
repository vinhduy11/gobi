import AppKit
import GobiClient
import GobiEditor
import GobiModel

/// One tab: the file name (with a dot while it has unsaved edits), the folder in grey when another tab has the same name, and a close
/// button. A preview tab is in italics.
private final class TabItemView: NSView {
    let path: String
    var onSelect: ((String) -> Void)?
    var onClose: ((String) -> Void)?
    var onPromote: ((String) -> Void)?
    var menuProvider: ((String) -> NSMenu?)?
    private let label = NSTextField(labelWithString: "")
    private let closeButton = NSButton()

    init(path: String, label tab: TabLabel, isActive: Bool, isDirty: Bool, isPreview: Bool, maxLabelWidth: CGFloat) {
        let title = tab.name
        self.path = path
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = (isActive ? ThemeColors.accent.withAlphaComponent(0.18) : NSColor.clear).cgColor
        layer?.cornerRadius = 6
        var font = NSFont.systemFont(ofSize: 12, weight: isActive ? .semibold : .regular)
        if isPreview { font = NSFontManager.shared.convert(font, toHaveTrait: .italicFontMask) }
        let color = isActive ? ThemeColors.uiText : ThemeColors.uiSecondaryText
        let text = NSMutableAttributedString(string: (isDirty ? "● " : "") + title, attributes: [.font: font, .foregroundColor: color])
        if !tab.hint.isEmpty {
            text.append(NSAttributedString(string: "  " + tab.hint, attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: color.withAlphaComponent(0.55)]))
        }
        // The attributed string carries the line break mode: a plain one wraps the name onto a second line.
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byTruncatingMiddle
        text.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: text.length))
        label.attributedStringValue = text
        label.maximumNumberOfLines = 1
        label.usesSingleLineMode = true
        label.lineBreakMode = .byTruncatingMiddle
        closeButton.bezelStyle = .inline
        closeButton.isBordered = false
        closeButton.image = NSImage(systemSymbolName: "xmark", accessibilityDescription: "Close \(title)")
        closeButton.imageScaling = .scaleProportionallyDown
        closeButton.target = self
        closeButton.action = #selector(closePressed)
        let row = NSStackView(views: [label, closeButton])
        row.spacing = 6
        row.edgeInsets = NSEdgeInsets(top: 3, left: 10, bottom: 3, right: 6)
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: leadingAnchor), row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.topAnchor.constraint(equalTo: topAnchor), row.bottomAnchor.constraint(equalTo: bottomAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 14), closeButton.heightAnchor.constraint(equalToConstant: 14),
            label.widthAnchor.constraint(lessThanOrEqualToConstant: maxLabelWidth),
        ])
        setAccessibilityRole(.radioButton)
        setAccessibilityLabel(title + (tab.hint.isEmpty ? "" : ", " + tab.hint) + (isDirty ? ", unsaved changes" : "") + (isPreview ? ", preview" : ""))
        setAccessibilityValue(isActive ? 1 : 0)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func mouseDown(with event: NSEvent) {
        onSelect?(path)
        if event.clickCount == 2 { onPromote?(path) }
    }

    override func otherMouseDown(with event: NSEvent) { onClose?(path) }   // middle click

    override func menu(for event: NSEvent) -> NSMenu? { menuProvider?(path) }

    @objc private func closePressed() { onClose?(path) }
}

/// A horizontal strip of tabs that follows a TabStrip; it only draws and reports clicks, the owner changes the model.
final class TabBarView: NSView {
    var onSelect: ((String) -> Void)?
    var onClose: ((String) -> Void)?
    /// The right-click menu of a tab, by the tab's path.
    var menuProvider: ((String) -> NSMenu?)?
    /// A double click on a tab: a preview tab becomes a normal one.
    var onPromote: ((String) -> Void)?
    private let stack = NSStackView()
    private let scroll = NSScrollView()
    private let listButton = NSButton()
    private var tabs = TabStrip()
    private var laidOutWidth: CGFloat = 0
    private(set) var titles: [String] = []

    /// Frames of the tab items in the bar's own coordinates, after layout. Empty when no tab is drawn.
    var itemFrames: [NSRect] {
        layoutSubtreeIfNeeded()
        return stack.arrangedSubviews.map { convert($0.bounds, from: $0) }
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        stack.orientation = .horizontal
        stack.spacing = 2
        stack.edgeInsets = NSEdgeInsets(top: 3, left: 6, bottom: 3, right: 6)
        // A stack used as a document view has no size unless it is pinned: the tabs set its width, the bar its height.
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.documentView = stack
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scroll.contentView.leadingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.contentView.bottomAnchor),
        ])
        scroll.hasHorizontalScroller = false
        scroll.drawsBackground = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scroll)
        // The list of every open tab, at the right end: a menu in most-recent order, for when there are more tabs than fit.
        listButton.isBordered = false
        listButton.image = NSImage(systemSymbolName: "chevron.down", accessibilityDescription: "Open files list")
        listButton.contentTintColor = ThemeColors.icon
        listButton.toolTip = "All open files"
        listButton.target = self
        listButton.action = #selector(showList)
        listButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(listButton)
        NSLayoutConstraint.activate([
            listButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6), listButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            listButton.widthAnchor.constraint(equalToConstant: 24), listButton.heightAnchor.constraint(equalToConstant: 24),
            scroll.leadingAnchor.constraint(equalTo: leadingAnchor), scroll.trailingAnchor.constraint(equalTo: listButton.leadingAnchor, constant: -4),
            scroll.topAnchor.constraint(equalTo: topAnchor), scroll.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: 32),
        ])
        setAccessibilityRole(.radioGroup)
        setAccessibilityLabel("Open files")
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    /// A strip of its own: the window colour with a hairline under it, so inactive tabs stay readable in both appearances.
    override func draw(_ dirtyRect: NSRect) {
        ThemeColors.tabStripBackground.setFill()
        bounds.fill()
        NSColor.separatorColor.setFill()
        NSRect(x: 0, y: 0, width: bounds.width, height: 1).fill()
    }

    /// With few tabs a name gets up to 220 points; as they multiply the names shrink (never below 110) and then the strip scrolls.
    private func labelWidth(count: Int) -> CGFloat {
        guard count > 0 else { return 220 }
        let chrome: CGFloat = 38   // padding, close button and spacing around a label
        let available = scroll.bounds.width - 12 - 28
        return min(220, max(110, available / CGFloat(count) - chrome))
    }

    /// Redraws the tabs for a new width of the bar.
    override func layout() {
        super.layout()
        if abs(bounds.width - laidOutWidth) > 1, !tabs.paths.isEmpty { reload(tabs) }
    }

    func reload(_ tabs: TabStrip) {
        self.tabs = tabs
        laidOutWidth = bounds.width
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        titles = tabs.paths.map { ($0 as NSString).lastPathComponent }
        let width = labelWidth(count: tabs.paths.count)
        var activeItem: NSView?
        for (path, label) in zip(tabs.paths, tabs.labels) {
            let item = TabItemView(path: path, label: label, isActive: path == tabs.active, isDirty: tabs.isDirty(path), isPreview: tabs.isPreview(path), maxLabelWidth: width)
            item.onSelect = { [weak self] in self?.onSelect?($0) }
            item.onClose = { [weak self] in self?.onClose?($0) }
            item.onPromote = { [weak self] in self?.onPromote?($0) }
            item.menuProvider = { [weak self] in self?.menuProvider?($0) }
            stack.addArrangedSubview(item)
            if path == tabs.active { activeItem = item }
        }
        if let activeItem { DispatchQueue.main.async { [weak self] in self?.layoutSubtreeIfNeeded(); activeItem.scrollToVisible(activeItem.bounds) } }
    }

    /// The menu of the list button: every open file, the latest used first, with its folder where names collide.
    func listMenu() -> NSMenu {
        let menu = NSMenu()
        let labels = Dictionary(uniqueKeysWithValues: zip(tabs.paths, tabs.labels))
        for path in tabs.recentPaths {
            guard let label = labels[path] else { continue }
            let title = (tabs.isDirty(path) ? "● " : "") + label.name + (label.hint.isEmpty ? "" : "  — " + label.hint)
            let item = NSMenuItem(title: title, action: #selector(listPicked(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = path
            item.state = path == tabs.active ? .on : .off
            menu.addItem(item)
        }
        return menu
    }

    @objc private func showList() {
        listMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: listButton.bounds.height + 2), in: listButton)
    }

    @objc private func listPicked(_ sender: NSMenuItem) {
        if let path = sender.representedObject as? String { onSelect?(path) }
    }
}
