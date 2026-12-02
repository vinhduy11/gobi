import Foundation

/// What a project keeps in `.gobi/settings.json`: its own theme, editor settings, Go toolchain choice and active environment.
/// Each value is the text the app already stores for that setting (`ThemeSettings.encoded()` and so on); nil means "not set here".
/// It never holds a path to a program: a folder from someone else must not be able to choose what Gobi runs.
public struct ProjectConfig: Codable, Equatable, Sendable {
    public static let relativePath = ".gobi/settings.json"
    /// `.gobi/.gitignore`: the folder is personal data and ignores itself, so the project's own .gitignore stays as it is.
    public static let ignoreFileText = "*\n"

    public var version = 1
    public var theme: String?
    public var editor: String?
    public var toolchain: String?
    public var activeEnvironment: String?

    public init() {}

    public static func decode(_ text: String) -> ProjectConfig? {
        try? JSONDecoder().decode(ProjectConfig.self, from: Data(text.utf8))
    }

    public func encoded() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (String(data: (try? encoder.encode(self)) ?? Data(), encoding: .utf8) ?? "{}") + "\n"
    }
}
