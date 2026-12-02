/// The open tabs of a project window: their order, which one is active and which have unsaved edits.
/// Tabs are identified by file path.
/// What a tab shows: the file name, and the folder (in grey) when another open tab has the same name.
public struct TabLabel: Equatable, Sendable {
    public let name: String
    public let hint: String
    public init(name: String, hint: String) { self.name = name; self.hint = hint }
}

public struct TabStrip: Equatable, Sendable {
    public private(set) var paths: [String] = []
    public private(set) var active: String? {
        didSet { if let active { recentPaths.removeAll { $0 == active }; recentPaths.insert(active, at: 0) } }
    }
    /// The open tabs, the one used last first.
    public private(set) var recentPaths: [String] = []
    /// The tab that a single click in the explorer opened: shown in italics and replaced by the next one, until it is edited,
    /// double-clicked or opened for real.
    public private(set) var previewPath: String?
    private var dirty: Set<String> = []

    public init() {}

    public var dirtyPaths: [String] { paths.filter(dirty.contains) }
    public func isDirty(_ path: String) -> Bool { dirty.contains(path) }

    public func isPreview(_ path: String) -> Bool { previewPath == path }

    /// Opens (or switches to) a tab. `preview` marks a tab that is new as a preview; an open tab is never turned into one,
    /// and opening a tab without `preview` makes a preview permanent. The caller closes the old preview first.
    public mutating func open(_ path: String, preview: Bool = false) {
        if !paths.contains(path) {
            paths.append(path)
            if preview { previewPath = path }
        } else if !preview, previewPath == path {
            previewPath = nil
        }
        active = path
    }

    public mutating func promote(_ path: String) { if previewPath == path { previewPath = nil } }

    /// A tab per path, with the folder added where names collide: as many folders as it takes to tell them apart.
    public var labels: [TabLabel] {
        let names = paths.map { $0.split(separator: "/").last.map(String.init) ?? $0 }
        return paths.indices.map { index in
            let name = names[index]
            let same = paths.indices.filter { names[$0] == name }
            guard same.count > 1 else { return TabLabel(name: name, hint: "") }
            let folders = { (i: Int) in Array(self.paths[i].split(separator: "/").dropLast()) }
            var depth = 1
            while depth < folders(index).count, same.contains(where: { $0 != index && folders($0).suffix(depth) == folders(index).suffix(depth) }) { depth += 1 }
            return TabLabel(name: name, hint: folders(index).suffix(depth).joined(separator: "/"))
        }
    }

    public mutating func select(_ path: String) {
        if paths.contains(path) { active = path }
    }

    public mutating func selectNext() { step(by: 1) }
    public mutating func selectPrevious() { step(by: -1) }

    private mutating func step(by offset: Int) {
        guard !paths.isEmpty else { return }
        let current = active.flatMap { paths.firstIndex(of: $0) } ?? 0
        active = paths[(current + offset + paths.count) % paths.count]
    }

    public mutating func setDirty(_ path: String, _ isDirty: Bool) {
        guard paths.contains(path) else { return }
        if isDirty { dirty.insert(path); promote(path) } else { dirty.remove(path) }
    }

    /// Renames a tab in place: same position, same active and edited marks.
    public mutating func replace(_ path: String, with new: String) {
        guard let index = paths.firstIndex(of: path) else { return }
        paths[index] = new
        recentPaths = recentPaths.map { $0 == path ? new : $0 }
        if previewPath == path { previewPath = new }
        if active == path { active = new }
        if dirty.remove(path) != nil { dirty.insert(new) }
    }

    /// Moves a tab to `index` (clamped); the active tab does not change.
    public mutating func place(_ path: String, at index: Int) {
        guard let from = paths.firstIndex(of: path) else { return }
        paths.remove(at: from)
        paths.insert(path, at: max(0, min(index, paths.count)))
    }

    /// Closing the active tab activates its right neighbour, or the left one when it was the last.
    public mutating func close(_ path: String) {
        guard let index = paths.firstIndex(of: path) else { return }
        paths.remove(at: index)
        dirty.remove(path)
        recentPaths.removeAll { $0 == path }
        if previewPath == path { previewPath = nil }
        if active == path { active = paths.isEmpty ? nil : paths[min(index, paths.count - 1)] }
    }
}
