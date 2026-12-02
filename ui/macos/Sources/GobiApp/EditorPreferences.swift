import AppKit
import GobiModel

/// Settings > Editor as stored in UserDefaults. A change posts `didChange`; every open editor applies it at once.
enum EditorPreferences {
    static let didChange = Notification.Name("GobiEditorPreferencesDidChange")
    private static let key = "gobi.editorSettings"

    /// The app-wide settings, whatever project is open.
    static var stored: EditorSettings {
        UserDefaults.standard.string(forKey: key).map(EditorSettings.decodeOrDefault) ?? EditorSettings()
    }

    /// The settings in force: the open project's from `.gobi/settings.json`, else the app-wide ones. A change goes where it is read from.
    static var current: EditorSettings {
        get { ProjectScope.current?.config.editor.map(EditorSettings.decodeOrDefault) ?? stored }
        set {
            let text = newValue.validated().encoded()
            if let project = ProjectScope.current { project.update { $0.editor = text } } else { UserDefaults.standard.set(text, forKey: key) }
            NotificationCenter.default.post(name: didChange, object: nil)
        }
    }

    /// Changes one value and stores the result.
    static func update(_ change: (inout EditorSettings) -> Void) {
        var settings = current
        change(&settings)
        current = settings
    }
}
