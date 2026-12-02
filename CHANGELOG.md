# Changelog

All notable changes to this project are documented here. Format: [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

## [0.1.5] - 2026-12-02

### Added
- Syntax highlighting for HTML (`.html`, `.htm`: tags, attributes, entities, comments, tags that span lines), CSS (properties, selectors, colours, numbers with units, at-rules, comments), JavaScript (`.js`, `.mjs`, `.cjs`, `.jsx`) and TypeScript (`.ts`, `.mts`, `.cts`, `.tsx`), including template strings over several lines. Code inside `<script>` and `<style>` is not coloured yet.
- Right-click an `.html` or `.htm` file (in the explorer, on its tab or in the editor) for Open in Browser: a list of the browsers installed on the machine, the default one first.

### Fixed
- A long tab name wrapped onto a second line; it is now cut with `…` in the middle, on one line.

## [0.1.4] - 2026-12-02

### Added
- Every project gets a `.gobi/` folder when it is opened. `.gobi/settings.json` keeps the project's theme, editor settings, Go toolchain choice and active environment (made from what the app had stored, so an older project changes nothing); Settings changes made with a project in front are saved there. The folder ignores itself with `.gobi/.gitignore`.
- Preview tabs: a single click on a file in the explorer opens it in an italic tab that the next click replaces; an edit, a double-click on the tab or on the file, or opening it any other way keeps it.
- A list button at the right end of the tab bar shows every open file, the latest used first, with a check on the active one.
- Tabs with the same file name show their folder in grey (`0001_x.sql  migrations`), as many folders as it takes to tell them apart.

### Changed
- About Gobi is its own themed window: the icon, the version, the build with its commit and release channel, the platform, the log folder, links to the release notes, the update check and the log folder, a button that copies the version information, and the licence.
- Tab names shrink as tabs multiply (never below 110 points) before the strip scrolls, and the active tab is scrolled into view.

## [0.1.3] - 2026-12-01

### Added
- Syntax highlighting for SQL (`.sql`), shell scripts (`.sh`, `.bash`, `.zsh`) and Dockerfiles (`Dockerfile`, `Dockerfile.*`, `*.dockerfile`): keywords, strings, comments, numbers and `$variables`. The status bar names the language.

## [0.1.2] - 2026-11-30

### Fixed
- Opening a file with no language service (a `.txt`, a dotfile, no extension) showed "Cannot reach gobid: gobid refused the connection: language \"plaintext\" is not supported" in the status bar: the editor asked gobid for a language server it does not have. It no longer connects for plain text.

## [0.1.1] - 2026-11-30

### Changed
- The environment (profile) button in the toolbar now sits right before the `go run` configuration, and the Go version popup moved from the toolbar to the bottom right corner of the status bar.

## [0.1.0] - 2026-11-24

### Fixed
- The project, branch, environment and Go version buttons in the toolbar were clipped to their placeholder width (`mqtt-`, `mast`): the toolbar measures an item once, so a width constraint set later did nothing. The item is now inserted again when its title changes.
- Code just below the visible lines (for example the next `func`) could show with no colour at all after gopls' semantic tokens arrived: only the paragraphs inside the viewport were coloured again, and TextKit does not re-validate paragraphs it already laid out beyond it. Every laid-out paragraph is coloured again now.

## [0.1.0-alpha.11] - 2026-11-23

### Fixed
- Copy in the Terminal (⌘C, Edit > Copy, Copy on select) put an empty string on the clipboard: the vendored SwiftTerm took the selection's start as both ends of a forward selection, so `getSelectedText` was always empty. Patched in `SelectionService.swift`, with `ClipboardTests` in `TerminalForkTests`.

## [0.1.0-alpha.10] - 2026-11-15

### Fixed
- A dependency added with `go get` had no completions until Gobi was restarted: gopls was never told that go.mod, go.sum or go.work had changed. The disk watcher now sends it `workspace/didChangeWatchedFiles` when one of them changes in the project folder.

## [0.1.0-alpha.9] - 2026-11-10

### Added
- Updates with Sparkle. Gobi > Check for Updates… and Settings > General > Updates check an appcast (GitHub Pages) and install a new release after you confirm; the app also checks about once a day. An update is installed only when its DMG carries a valid EdDSA signature from the release key, so a tampered or unsigned download is refused. Settings > General > Include pre-releases (on by default in an alpha, beta or rc build) decides whether pre-releases are offered. The release workflow signs the DMG and publishes the appcast (`scripts/publish-appcast.sh`, `scripts/appcast.py`); `scripts/sparkle-key.sh` manages the key. This build is the first with updates, so it has to be installed by hand once.
### Added
- Source control (the block in the sidebar) has a right-click menu on its changed files: Open, Show Diff, Stage, Unstage, Discard Changes…, Add to .gitignore (untracked files; a root-anchored pattern, written to the project's .gitignore), Reveal in Finder, Copy Path and Copy Relative Path. The rows can be selected together, and the menu then acts on all of them. `--selftest-git` covers it.

## [0.1.0-alpha.8] - 2026-11-10

### Fixed
- CI: `TestUntrustedWorkspaceRunsTheServerWithLocalToolchain` failed whenever `GOTOOLCHAIN=local` was set in the environment, as it is on GitHub's runners; it was passing there only through the test cache. The test now sets the variable itself. The 0.1.0-alpha.7 tag was cut before this and its release workflow failed on the test, so that release was never published; alpha.8 carries the same changes.

## [0.1.0-alpha.7] - 2026-11-10

### Added
- Settings > Appearance: a Theme list (Islands Light, Islands Dark, High Contrast, Solarized Light, Solarized Dark, One Light, One Dark) with Sync with OS, an Editor color scheme list ("Theme default" or any theme's editor colours), an Accent colour (four presets or a hex value) and Different tool window background. The theme colours the windows, the editor and its syntax colours, the gutter and the terminal. With Sync with OS on, a theme of the other brightness is swapped for One Light or One Dark when macOS is in the other mode.

### Changed
- One Dark now uses the colours of JetBrains One Dark, sampled from its screen: frame #22252A around panels of #292C33, accent blue #4670DA. The sidebar, bottom panel, inspector, tab strip and terminal take the panel colour (a lighter or darker one with Different tool window background); the title bar and status bar keep the frame colour. Folder and file icons use the JetBrains greys, blue, green, yellow and orange, and the toolbar icons take the theme's icon colour, with its green for Run and a healthy environment and its red for Stop.

- Solarized Dark follows JetBrains Solarized Dark, sampled from its screen: frame #173541 around panels of #0E2A35, code text #839496. The labels of the file tree, tabs and panel titles take a tone per theme (One Dark #C8CFDC, Solarized Dark #93A1A1) instead of the system's white.

- All seven themes follow their JetBrains screens: the frame, editor and syntax colours were sampled from them (Islands Light and Dark, High Contrast, Solarized Light and Dark, One Light and Dark). The file tree takes the editor's colour; the terminal and bottom panel take a shade off it in Islands Light and High Contrast. Solarized numbers are cyan, as there. Toolbar icons are grey in the light themes.
- The sidebar, editor, bottom panel and inspector are rounded panels with gaps between them and a margin around, over the theme's frame colour, as in JetBrains.
- The tab strip is darker than the editor in Solarized Dark; terminals use the Solarized sixteen ANSI colours in the Solarized themes; HTML files get a green `<>` icon.

- Semantic highlighting: gopls' semantic tokens colour what the lexer cannot tell apart, as JetBrains does: types, functions and methods, parameters, struct fields, constants, package names, and `//go:` directives (drawn like annotations). Each theme has its own colours for them, sampled from JetBrains (One Dark types yellow, functions blue, parameters and fields red; Solarized types yellow, the rest blue; Islands and High Contrast keep the plain text colour). gobid switches the gopls option on (`ui.semanticTokens`, off by default). Lines being typed fall back to the lexer's colours until gopls answers; lines below an inserted or deleted line move with it. `--selftest-semantic` covers it.

### Changed
- SwiftTerm is now vendored (`ui/macos/Vendor/SwiftTerm`, 1.5.1, MIT) and patched at the source instead of worked around from outside: a hover is no longer reported to programs as a click (Claude Code clicked whatever the pointer passed over), `CSI > 4 m` is no longer an underline, `4:3` and `38:2::r:g:b` sub-parameters are read properly, `resetNormalBuffer` no longer leaves the terminal on a stale buffer, and the wheel reaches full-screen programs. The patches and how to take a newer upstream are in `VENDORED.md`; each has a test in `TerminalForkTests`. The output filter and the wheel monitor that worked around two of them are removed.

### Fixed
- After reopening a project, the editor could come back scrolled a few points sideways. The restored caret was revealed while the window was still narrow, and the sideways scroll stayed when the window grew. For two seconds after a reveal, a growing view now gives back the left edge once the caret fits there.
- The sidebar and inspector dividers could not be dragged. The panels' widths were pinned (a required width, then a holding priority above the 490 NSSplitView moves a divider with, and the minimum widths of the hidden Commit and Tests tabs). They start 260 and 250 pt wide, drag both ways down to 180 and 200 pt, and keep their width when the window or the sidebar tab changes. `--selftest-terminal` checks it.
- The Explorer sidebar was a flat grey under a dark theme (the source-list material); it now shows the theme's window colour.
- Terminal: a stray `%` and blank rows showed above the first prompt. The terminal's buffer was made before the view had its real width, so it kept the narrow starting width and wrapped the line of spaces zsh prints after its end-of-line mark. The buffers are now remade with `resetToInitialState` once the view is sized (`resetNormalBuffer` left the terminal on the old buffer, which stopped following the view: a terminal made taller drew only its first rows and left the rest black), and gobid starts the shell at the view's size (it waits for the first message, a resize) instead of 80x24.
- Settings > Appearance: the colour-wheel swatch opens the system colour panel to pick any accent (it only moved the cursor to the hex field before).
- Changing the theme while a file is open left the code in the old theme's colours (dark grey on a dark background). The visible text is now recoloured at once.
- Settings opens centred over the window it was opened from (or on the screen), instead of where it was last.

### Changed
- The System / Light / Dark switch in Settings > Editor is replaced by Settings > Appearance. The default theme is One Dark; Sync with OS is off until you turn it on, and choosing a theme turns it off.

## [0.1.0-alpha.6] - 2026-11-09

### Added
- Terminal: a dim "Starting shell…" line shows while the shell starts, and goes away with the first output.

### Fixed
- Terminal: the mouse wheel did nothing in full-screen programs such as Claude Code. It is now sent to the program as wheel events (or arrow keys on the alternate screen); Shift keeps the local scrollback.
- Terminal: everything was underlined after Claude Code started, because SwiftTerm read `ESC[>4m` (modifyOtherKeys reset) as "underline on". Gobi now drops that sequence from the shell's output.
- Terminal: a line printed while the view was narrow showed its last character repeated to the right edge once the panel was wider. The terminal view now recomputes its columns after every layout that changes its size.

## [0.1.0-alpha.5] - 2026-11-06

### Added
- GitHub Actions: `ci.yml` (vet, race tests, Swift tests, layer check, build on pushes and pull requests) and `release.yml` (a pushed `v*` tag builds the DMG on macOS and publishes the GitHub release with notes).

## [0.1.0-alpha.4] - 2026-11-06

### Added
- Generate… in the macOS app (⌃N, the editor's right-click menu, the Edit menu): a popup at the caret listing what applies to the struct, function, interface or empty file under it (from gopls' document symbols), "Design Pattern ▸" with the 22 patterns by group, a dialog with the pattern's parameters, per-field ticks, an "Insert: current file / new file" choice and a live preview, and gopls' "Fill struct" when it offers it (`codeAction/resolve`). Insertion is one `apply`, so one Undo restores the text; a reply for a buffer that changed meanwhile is dropped. Files (tests, patterns written to a new file) are created in the project and opened. `--selftest-generate` covers it.
- Explorer > Generate ▸ on a folder: HTTP Handler…, Message Consumer…, Repository…, Config Loader… and Worker with Graceful Shutdown… (stdlib-only templates in `core/internal/generate`, each with a golden and a go vet / go test run), and "Implement Interface…" for an interface declared in the same file.
- Swift client for `generate/list`, `generate/preview` and `generate/render` with decoding tests on core's golden bytes; presentation state (popup entries by group, dialog form with hints) in `GobiModel`.
- The language client now declares code action resolve support (with `dataSupport`), so gopls sends refactorings such as Fill struct as data and Gobi asks for the edit with `codeAction/resolve` when you choose one; Organize Imports and the Code Actions menu resolve the same way.

### Fixed
- The Generate dialog could not be used: it was released as soon as it appeared, so Generate, Cancel and the live preview did nothing. It is now kept alive while open; the preview and multi-line fields show their text, and long labels ("Handler interface") are no longer cut off.

## [0.1.0-alpha.3] - 2026-11-06

### Added
- Usages tab in the bottom panel: "Usages of `Server.Start` - 12 in 4 files", a tree of file, enclosing function and line with the match in bold, a Tests checkbox (`_test.go`), Rerun, Previous and Next (⌥↑ / ⌥↓), Return opens the line. Find Usages (Go menu and editor menu, ⌥F7) always opens it; Find References (⇧F12) and the code lens "N references" open it when there is more than one hit (one hit still jumps at once). Open files are read from the live buffer and closed files from disk off the main thread (each file once); the enclosing functions come from gopls document symbols, four closed files at a time, a failing file is listed as "file scope"; at most 5000 usages and then a "Show more" row. A result is marked out of date, with Rerun, when a file it came from changes, and a usage whose line was deleted or moved is not opened. Self-test `--selftest-usages`.
- Control method `project/templates` (read-only): id, order, group, title, summary and availability of every template, so the New Project list comes from gobid. The app keeps the built-in list as the offline fallback. Wire layout in `docs/architect/wire-protocol.md`.
- New Project templates "Message consumer" and "Scheduled job" (group Service), stdlib-only and complete offline. The consumer is a worker loop over a one-method `Source` interface with a handler, `sync.WaitGroup` shutdown, a context cancelled on Ctrl-C/SIGTERM and a sample test with a fake source; the job runs once or every `-every` interval, stops on Ctrl-C and exits with status 1 when it fails. Each template has a golden-file test and is checked with `gofmt -l`, `go vet` and `go test` in a temporary module.
- The 22 classic design patterns as Generate items in `core/internal/generate` (creational, structural, behavioral; idiomatic Go forms: functional options for Builder, `sync.Once` for Singleton, `iter.Seq` for Iterator on Go 1.23+ and `Next()`/`Value()` before, middleware for Decorator, and so on). Each asks for names, method signatures and fields with defaults, inserts into the current file or creates `<pattern>.go`, and names the pattern with its refactoring.guru link. Wire: additive request fields 17 (module Go version), 18 (parameter answers), 19 (target) and list item fields 6 (group), 7 (parameters). No UI yet.
- Core engine for Generate: `core/internal/generate` renders constructor, getters and setters, `String()`, error type, functional options, table-driven test, `main()`, HTTP handler and mock of an interface; edits come back final (formatted, imports edited via `go/ast`). New control messages `generate/list`, `generate/preview`, `generate/render` (see `docs/architect/wire-protocol.md`). No UI yet.
- Opt-in `TestGoplsCodeActionInventory` (`GOBI_REAL_GOPLS=1`) and the written inventory in `docs/implement/generate.md`.

### Changed
- The New Project list follows the mock: groups Go module, Service (HTTP service, gRPC service, Message consumer, Scheduled job), Workspace and Other. gRPC service stays listed but unavailable.
- Internals: the bottom panel keeps its tabs by id (`PanelTab`), so adding a tab no longer shifts saved sessions or call sites (old sessions migrate); the language client advertises hierarchical document symbols and reads symbols with ranges, detail and document version (`DocumentSymbolInfo`). References, Implementations and hover answers that were overtaken by a newer request or an edit are dropped (code lens counts and completion already were).
- Every menu item starts with an icon (SF Symbol): the menu bar, the right-click menus, the ⋮ menu and the lists of branches, recent files and projects, toolchains and environments. macOS 26 drew icons only on items with a system action (Cut, Copy, Paste, Hide, Quit, Minimize…), so the menus looked uneven; those items now carry an explicit icon like the rest. Names are in `GobiModel/MenuIcons.swift` (one entry per menu title, tested), and the self-test checks that no item is bare.

## [0.1.0-alpha.2] - 2026-11-06

### Added
- Run and Debug in the right-click menu of a Go file, in the Explorer and in the editor, named after the file (`Run ‘main.go’`, `Debug ‘main.go’`); a test file offers `Run Tests in ‘x_test.go’` instead of Debug, limited to its package; other rows get neither.
- Folders without a go.mod: Run passes the Go files of the folder (`go run main.go util.go`, the files that share the open file's package) instead of `.`, and Run Tests passes them with the `_test.go` files; the Output pill shows what ran. A go.mod in the folder or a parent inside the project, or a go.work, keeps the old behaviour. The core run channel accepts several `.go` files for run and test (no `..`, no absolute paths, not mixed with package patterns).
- A notice in the editor for a Go file in a project with no go.mod: "Create go.mod" and "Not Now" (remembered per project; Restricted Mode shows the text without the button). Create go.mod writes `module <folder name as a module path>` and `go <major.minor of the Go in use>` in the project root, refreshes the explorer, the inspector and the status bar and restarts gopls for the open Go files. Also in the Explorer menu (only while go.mod is missing and the project is trusted).
- Explorer > New > Go Package…: a folder and a file of the same name with `package <name>` (the name must be a Go identifier and not exist yet).

### Fixed
- Accepting a completion left the letters typed after the list opened: typing `pac` and choosing `package` gave `packageac`. gopls' replace range is worked out when the request is sent (after `p`), so the later `ac` was not replaced; the range is now stretched to the caret.
- The Source control block under the Explorer and the bottom panel (Problems, Tests, Terminal, Output…) had a fixed height; both now have a divider you can drag (minimum heights keep them usable, the position is remembered).
- A double click on a folder in the Explorer opens or closes it.
- Git status could show an older state: refreshes run side by side and a slow, older answer arriving last replaced the newer one (changed files missing from the Commit tab, a ticked file losing its tick). Only the newest refresh is applied now.

## [0.1.0-alpha.1] - 2026-11-06

### Added
- Terminal font: Settings > Terminal has a font family (SF Mono, Menlo, Monaco, Courier New and any installed Nerd Font), and installed Nerd Fonts are used automatically for the Powerline and file-type icons that prompts such as powerlevel10k and starship draw, which showed as boxes before. When no Nerd Font is installed the pane says how to get one.
- Explorer drag and drop: drag files and folders onto a folder to move them (open tabs follow; never into itself or outside the project).
- `docs/macos-security.md`: how to open an unsigned alpha on macOS (Open Anyway in Privacy & Security on macOS 15 and later, right click > Open before), the checksum check, the permission prompts, what Gobi does on your machine, and how to remove it. Linked from the README and the release notes.
- Typing help in the editor: a bracket or quote types its partner (`{` gives `{}`, with the caret between), a closing bracket typed before the same one moves over it, Backspace between a pair removes both, an opener typed over a selection wraps it, and a quote after a word (an apostrophe) is left alone. Return keeps the indentation of the line, one level deeper after `{`, `(` or `[`, and between `{` and `}` it opens a block. Two switches in Settings > Editor ("Close brackets and quotes", "Keep indentation on a new line"), on by default; nothing happens while an input method is composing text.
- Explorer > New > File…, Folder…, Go File… and Go Test File… make the entry in the clicked folder (or next to the clicked file), refresh the explorer and open a new file. A Go file takes the package of the Go files already in the folder, else the folder's name; a test file gets the `_test.go` suffix and a `testing` import; a name that exists, is empty or contains `/` is refused with a note in the status bar.
- Versioning for releases: the `VERSION` file (Semantic Versioning, now `0.1.0-alpha.1`) is the one source. `make-app.sh` writes it, the build number (the number of commits) and the commit into Gobi.app and into `gobid` (`gobid version`); About Gobi shows them; the DMG is named `Gobi-<version>.dmg` with a `.sha256`. `scripts/release.sh VERSION` cuts a release on `main` (VERSION, CHANGELOG section with compare links, commit, annotated tag `vVERSION`), `scripts/release-notes.sh` writes GitHub release notes (summary, Download table with checksums, What's new, All changes, Full Changelog) and `scripts/publish-release.sh` creates the GitHub release (pre-release for alpha, beta and rc) with the GitHub CLI. See `docs/release.md`.
- Git: Amend (the git channel's commit request has a flag that amends the last commit; ticking Amend with an empty message fills in the last message) and a Stash segment listing the stashes with Apply, Pop and Drop (git channel kinds 36 to 39, a number field holds the stash index). Commit and Push commits, then pushes.
- Explorer > Cut, Copy, Paste, Delete…, Refactor > Rename… (⇧F6) and Move… (F6) work (also ⌘X ⌘C ⌘V ⌫ in the explorer). Cut and Copy put the file URLs on the pasteboard, so Finder can paste them and Gobi can paste files copied in Finder; a name already there gets `name copy.ext`, `name copy 2.ext`; a folder cannot go into itself. Delete asks first (naming the items and any unsaved edits) and uses the Trash. Rename and Move keep open tabs (text, caret, unsaved edits), breakpoints and the language server in step, also for files below a renamed folder. Only items inside the project folder are touched. The explorer keeps its expanded folders and no longer opens files by accident after a refresh.
- Explorer > New > File…, Folder…, Go File… and Go Test File… make the entry in the clicked folder (or next to the clicked file), refresh the explorer and open a new file. A Go file takes the package of the Go files already in the folder, else the folder's name; a test file gets the `_test.go` suffix and a `testing` import; a name that exists, is empty or contains `/` is refused with a note in the status bar.
- Logs: `gobid` writes its JSON log to `~/Library/Logs/Gobi/gobid.log` (`-log FILE`, `-` for stderr; `GOBI_LOG_DIR` moves the folder) and the app writes `gobi.log` there (start with version and system, clean quit, gobid connection problems, missing go/gopls/dlv, run/debug/terminal start errors, uncaught Objective-C exceptions, fatal signals). Private files, rotated at 2 MB with four old copies; paths are reduced to their last element. A panic while serving one client is logged with its stack and no longer takes gobid down. `gobid version` prints version, commit and platform. A `running` marker tells the next start that the last run ended abnormally (a notice with Reveal Logs). Help > Open Logs Folder and Copy Diagnostics; Settings > Advanced has Open Logs Folder.
- `ui/macos/scripts/make-dmg.sh` packs `dist/Gobi.app` into `dist/Gobi-<version>.dmg` with an Applications shortcut.
- Run on Multiple Go Versions keeps the last result per project (vet and test per Go version: pass or fail, time, a short output excerpt shown as a tooltip) in preferences under `gobi.multiversion.<project>`, shows it again when the window reopens with a "last run: 5 min ago" line, and has a Clear button. The Install Version sheet now has Cancel next to Done and is covered by the toolchain self-test as a sheet on the Toolchains window. Mock updated.
- Settings > Advanced: the Large files limit now applies to files that are already open (read-only past the new limit, editable again under it), and a new gopls path restarts the language server of open Go files at once; the captions no longer say "applies to files opened after the change". `--selftest-settings` covers both.
- Unsaved-edit recovery is also written every 20 s while a project window is open (only buffers whose text changed since the last write), so a crash no longer loses the edits; buffers are still deleted on save, discard and close of the tab.
- Profiler Source view shows just the selected function (its declaration line to its closing brace, found by a brace scanner that skips strings, runes, raw strings and comments) with a "Show whole file" checkbox. `profile/lines` also returns the function's declaration line (field 3).
- Code lens: a grey "N references · M implementations" after each top-level func, method, type and interface method of a Go file, and "run test" after test functions; a click runs Find References, Go to Implementation or the test. Counts come from gopls for the declarations near the screen, after typing or scrolling pauses, cached per declaration and document version, at most 200 a file. Settings > Editor > Show code lens (default on). Drawn at the end of the declaration line, not in a line above it (mock updated). `--selftest-codehelp` covers counts, the implementation lens, the click flow, caching and the switch.
- Menu bar as in the Menus mock: Gobi, File, Edit, View, Go, Build, Run, Git, Window, Help (Debug is part of Run). Items with a feature behind them are live, the rest stay disabled. Git menu: Commit…, Push, Update Project, Pull, Fetch, Merge, Rebase, Abort/Continue Rebase, Skip Commit, Abort Merge, Resolve Conflicts (lists the files in conflict and opens the first), Branches, New Branch, New Tag, Reset HEAD (soft/mixed/hard; hard asks again), New Worktree, Worktrees (open or remove), Show Git Log, Patch (create from changes, apply), Uncommitted Changes (stash, unstash, roll back all), Current File (diff, stage/unstage, roll back), Manage Remotes (list, add, remove), Clone, and Continue/Abort Revert and Cherry-Pick; the items for a merge, rebase, revert or cherry-pick in progress are enabled only while one is. Build menu: Build Project (`go build ./...`), Build Module (the open file's package), Rebuild Project (`go build -a ./...`), output in the Output tab. Run menu: Stop (debug session or run), Resume/Step actions, Evaluate Expression…, View Breakpoints…. Edit: Copy Path, Sort Lines, Reverse Lines (one undo step), Paste as Plain Text, Start Dictation…, Emoji & Symbols. View: Recent Files (kept per project), Reset Font Size in All Editors. Window: New Window, Next/Previous Project Window (⌘`, ⇧⌘`). Shortcut conflicts with existing Gobi keys are listed in `docs/implement/menu-shortcuts.md`.
- gobi daemon: git channel kinds 15–35 (tag, reset, stash, unstash, abort merge, rebase with abort/continue/skip, patch, apply patch, continue/abort revert and cherry-pick, remotes, worktrees), a list reply (kind 8), a second text argument (field 9) and an `operation` field in the status reply; the run channel's `build` accepts `-a`. git never opens an editor (`GIT_EDITOR=true`).
- Tests panel: a "Filter tests" box narrows the tree by a case-insensitive substring of test or package names (Esc clears).
- Find in Files: Replace on a single match, a per-file checkbox that leaves a file out of Replace All, and a dropdown with the last 10 searches. Mocks updated.
- Signature help: typing `(` or `,` inside a call shows gopls' signature in a small popup above the caret with the active parameter in bold; Esc or `)` closes it; Edit > Parameter Info (⇧⌘Space) asks on demand. Snippets in completion: gopls' snippet items insert their text, select the first placeholder, Tab moves to the next one and ends after the last (`--selftest-codehelp` covers both).
- Profiler: a filter box narrows the Top table and the flame graph by function name; a Source view shows the selected function's file with flat and cumulative cost per line (double click opens the file at that line); Compare… diffs the open profile with another file (Top sorted by absolute change); the Capture menu gains Allocations, Goroutines, Mutex contention and Blocking presets. New control methods profile/lines and profile/diff.
- Git: Merge into Current Branch… in the branch menu (pick a branch, confirm; a merge commit is made without an editor, and a conflict aborts the merge, leaves the tree as it was and names the files). gobid: git channel kinds 13 (merge) and 14 (fetch).
- Settings that were drawn disabled and are now live: Terminal start folder (project or home), scrollback lines and Copy on select; Confirm before quitting with unsaved changes or running work; Git program path and Fetch interval (the app fetches on a timer while a project window is open); gopls path; Large files (the line length over which a file opens read-only). The handshake has a `tool` field (git path on the `git` channel, gopls path on the `lsp` channel). "Check for updates automatically" stays disabled: there is no update server.
- A green Run button in the gutter on each test function of a `_test.go` file runs just that test.
- Go to Implementation (⌘F12, editor menu): gopls' implementations of the interface or method at the caret; one result opens at once, several are offered in a menu.
- Git: Pull (fast-forward only), Push (a branch with no upstream is published to the first remote; the button shows the count ahead) and Discard Changes… in the Changes list menu (asks first; a tracked file goes back to the last commit, an untracked one is deleted). gobid: git channel kinds 10–12; git never prompts for a password on a terminal.
- Output links and failing lines: a `file.go:12:5` mention in the Output panel (compiler errors, test failures, stack traces) is a link that opens the file at that line; picking a failed test, or a message under it, in the Tests tab does the same. Paths printed relative to a package are found by their tail.
- Release plumbing: `make-app.sh` signs with `SIGN_IDENTITY` (Developer ID, hardened runtime) and `notarize.sh` notarizes and staples with a keychain profile; `scripts/ci.sh` and `.gitlab-ci.yml` run the Go checks and, on a macOS runner, the Swift tests, layer check and build. Not run here: no signing identity or runner is available.
- Session restore and changes on disk: a project reopens with the same tabs, the caret of each, the active tab and the panel, sidebar and inspector layout (files that are gone are skipped; unsaved edits are not restored). Gobi checks the open files and the explorer's listed folders about once a second and when the window is focused: a file nobody edited here reloads quietly ("updated from disk"); one with unsaved edits shows a notice with Reload from Disk and Keep Mine; a deleted one offers Close Tab and Keep Open; files created or removed outside appear in the explorer without losing what is expanded. `--selftest-session` covers it.
- Recovery of unsaved edits: when a project window closes or Gobi quits, each edited buffer is kept (text plus the file's signature) under Application Support/Gobi/Recovery, one file per project and file, never inside the project. On the next open the tab comes back marked as edited with a notice: "Restored unsaved changes" (Keep / Discard), or, when the file changed on disk since, Keep Mine / Reload from Disk. A buffer is deleted when saved, reloaded, discarded or the tab is closed. Mock board added to `ExternalChange`.

### Changed
- The build output folder `dist/` (Gobi.app, Gobi-<version>.dmg) is now at the repository root instead of `ui/macos/dist/`; `make-app.sh`, `make-dmg.sh` and `notarize.sh` use it, and the root `.gitignore` ignores it.
- Git moved from the bottom panel to a fifth sidebar tab, "Commit" (an icon segment, tooltip Commit), laid out like IntelliJ's Commit window: Commit, Stash and Log segments, a toolbar (Refresh, Roll Back, Update, Show Diff, Expand all, Collapse all), the changes in "Changes" and "Unversioned Files" groups with a checkbox per file and per group (ticking stages, unticking unstages), then Amend, the commit message, Commit and Commit and Push, and a gear that opens Settings > Git. "No local changes" shows when the tree is empty. The bottom panel's Git tab is now "Diff" and shows only the diff of the file picked by double click, the eye button or Git > Current File > Show Diff. Git > Commit… and the Commit… button of Source control focus the message field instead of opening a sheet; Show Git Log opens the Log segment. The Push button with its count is gone (Commit and Push replaces it; the branch name shows the count ahead).
- Run > Debug replaces the Debug menu (Start Debugging is now Debug, Continue is Resume Program, Toggle Breakpoint is Toggle Line Breakpoint, Restart is under Debugging Actions); Find in Files… moved out of the Find submenu to the Edit menu, as in the mock. A custom shortcut set for a renamed Debug item in Settings > Keymap must be set again.
- Toolbar: the run target, Run and Debug sit on the right beside a ⋮ menu (Profile, Run Tests, Run Test at Cursor); Environment and Go version moved next to the branch.
- Changes on disk are noticed through file-system events (FSEvents on the project folder, coalesced to about 150 ms) instead of a one-second poll; a 10 s poll stays as a fallback.
- JSON and Markdown in the window: the status bar names the built-in language service and the open file's problems ("JSON · 1 problem"); the Explorer marks files that have an error with a red `!`; "This file" in the inspector shows the language and the indent (JSON, with Format on save) or the headings and the preview mode (Markdown); Format on save works for JSON (two-space indent); Settings > Languages has Go, JSON (report syntax errors, format on save) and Markdown (how files open: Source, Split or Preview). A Markdown file has a Source | Split | Preview switch and a preview rendered by gobid in a web view that runs no scripts and loads nothing from outside; links open in the browser only when they are http or https.
- Find and Replace in Files (Edit > Find in Files…, ⇧⌘F; Find in Files… and Replace in Files… in the Explorer menu, which limits the search to that folder): the new Find tab has the query with Match case, Whole word and Regular expression, a file filter such as `*.go`, results grouped by file (click opens the match), and a replacement. Replace All and Replace in File change open files in the editor (one undo step each, left unsaved) and rewrite the other files; a match that changed since the search is skipped. gobid searches (`search/files`): git's file list when the project is a repository (ignored files left out), otherwise every file outside `.git`, `node_modules` and hidden folders; binary files and files over 2 MB are skipped; at most 2000 results.
- Settings, all tabs: General (launch behaviour, recent-project count, Forget Recent Projects, trusted folders with Remove), Keymap (search every command, change a shortcut by pressing the keys, a shortcut already in use is refused, Reset; the new shortcut reaches the menu bar, the Command Palette and the Keyboard Shortcuts list), Terminal (shell, font size, cursor style and blink, Option as Meta, bell; applied to open terminals), Git (explorer colours, gutter marks, refresh on focus, warning for a long first line of a commit message) and Advanced (gobid status and Restart, log level, Check Setup, Reset All Settings). Controls without a feature behind them (updates, quit confirmation, git path, fetch, scrollback, start folder, copy on select, gopls path, large-file limit) are drawn disabled.
- gobid: `daemon/status`, `daemon/loglevel` and `daemon/stop` on the control channel.
- Environments (Run > Manage Environments…, the toolbar popup and Run > Environment): profiles kept in `.gobi/environments.toml` with env files (later overrides earlier), variables (override the files), secrets (only their names are written; the values go to the macOS Keychain), Go settings (build tags and GOFLAGS, GOOS, GOARCH) and safety switches. The active profile's environment goes with Run, Test and Debug; a table shows the services it points at and whether they are local; a profile with non-local services asks before a run starts. Without a profile file, runs behave as before (the project's `.env`).
- Terminal, second round: Split Terminal (⌘\\ while a terminal has focus) puts a second shell beside the first in the same tab; the terminal menu lists the shells /etc/shells names (the login shell marked) and the choice applies to new terminals; Find in Terminal (⌘F, counts matches, steps with the arrows, Esc closes) and Clear (⌘K) work on the focused terminal; View > New Terminal (⌃⇧`) opens a shell from anywhere; the Restricted notice has Learn More. gobid takes the shell in the handshake only when /etc/shells lists it.
- Source control, second round: marks in the editor gutter for changed lines (green bar added, blue changed, red wedge where lines were removed); a Source control block under the Explorer (branch with ↑ahead, changed files with M/A/D/? letters, Commit…); the Git tab with Changes (STAGED and CHANGES, + and − to stage and unstage, coloured diff) and Log; Commit… (stages everything when nothing is staged); the branch button lists branches, switches and creates them. gobid's git channel answers diff, branches, checkout, stage, unstage, commit, log and changed-lines requests; paths and branch names are checked before git runs.
- Profiler (pprof): Profile (⌘I, or the toolbar button) opens the Profiler tab with the project's saved profiles (`.gobi/profiles`, ignored by git), a flame graph, the Top table (flat, cumulative, percentages), a chooser for the sample type and an inspector with the selected frame's cost, callers and callees, plus Open source. CPU or heap can be captured from a running program that serves net/http/pprof (loopback addresses only); any .pprof file can be opened. gobid reads the profile format itself (`profile/load`, `profile/capture`).
- Debugging, second round: Watch expressions (kept per project), conditional breakpoints (Debug > Add Conditional Breakpoint…, orange dot), expandable variables (structs, slices, pointers), the goroutine list (pick one to see its stack), Attach to Process…, inline values after the end of lines while paused, and the left Debug navigator (call stack, goroutines, breakpoints; the fourth sidebar tab, opened when a session starts). Show Goroutines opens it. The Debug and Profiler mocks now have the same toolbar as Main.
- Debugging with Delve: breakpoints (click the gutter, or Debug > Toggle Breakpoint ⌘\\) shown as red dots and kept per project; Debug > Start Debugging (F5), Stop, Restart, Continue, Step Over (F10), Step Into (F11), Step Out (⇧F11) and the toolbar Debug button; the paused line is highlighted; the Debug tab shows the call stack and the variables of the selected frame. gobid forwards the program's stdout and stderr as DAP output events (Delve does not), and the program is built outside the project folder. Watch expressions, conditional breakpoints, the goroutine list, attach and expanding variables came afterwards (see the entries below).
- Run on Multiple Go Versions (Run menu and the Go Toolchain menu): pick installed Go versions (the newest patch of each minor), press Run, and `go vet` then `go test ./...` run once per version, one after the other, with a table of results (vet, tests passed or the first failure, time) and a Stop button.
- Install Go versions from the Toolchains window: the Install Version sheet lists the newest patch of each recent Go from go.dev and installs one into `~/sdk` with `golang.org/dl` (only after Install is pressed); Check for updates says when a newer patch of your newest Go exists. The mode control (Auto / Pinned / Installed only) and the list now set the project's Go. Control methods `toolchain/available` and `toolchain/install`.
- Go version per project: Run > Go Toolchain submenu and the toolbar popup list Auto (follows go.mod) and every Go found on this machine (the one on PATH and those under `~/sdk`); the check mark is the version Run, Test and Vet use. The run channel takes the Go folder (field 7); the program is started with that GOROOT first on PATH and `GOTOOLCHAIN=local`. A version that is not installed stops the run with a message.
- Settings > Editor is live: font and size, line height, indent (tabs or spaces; Go files always keep tabs), tab width, line numbers, invisible characters (→ tabs, · trailing spaces, ¶ line ends, drawn over the visible lines only), wrap long lines, ruler at a column, and auto save (off, after a delay of one second, or when the window loses focus). Changes apply to every open editor at once. Auto save is on by default, as in the mock.
- Self-test for the built-in JSON and Markdown services (`GobiApp FOLDER --selftest-lang`): JSON syntax errors reach the Problems panel, Format Document pretty-prints JSON, and the outline lists JSON keys and Markdown headings. All `--selftest*` flags now run quietly.
- Setup window (Help > Check Setup…, and at launch when go or gopls is missing): lists go, gopls, dlv and git, installs gopls and dlv with `go install` only after the user presses Install, and shows how to get go and git. Backed by `tools/check` and `tools/install` on the control channel.
- Run and Test add the project's `.env` file to the program's environment (Settings > Editor > Run turns it off). The run channel takes an optional environment file inside the project (`-` for none); values are never logged.
- `dap` channel: `gobid` starts `dlv dap` for a trusted project and passes Debug Adapter Protocol messages through. The Debug UI (panel, gutter, navigator) is described in the Debug entries above.
- Go Toolchains window (Run > Manage Go Toolchains…): lists the Go on PATH and the versions under `~/sdk`, newest first, with what go.mod asks for. Choosing a default, installing versions and running on several versions are drawn disabled.
- Settings window (⌘,) per the Settings mocks: Editor and Languages tabs. Live today: appearance (System/Light/Dark), and the On save options format file, trim trailing whitespace and final newline (the last two are new and on by default). Other tabs and controls are drawn disabled until their features and mocks exist.
- Git status: a read-only `gitsvc` service and a `git` channel in gobid (trusted workspaces only). The explorer colours names by git state (modified, added/untracked, renamed, deleted/conflict, ignored; folders inherit from their contents), and the status bar shows the branch from git. Refreshed on open, save and window focus.
- Format on save for Go files (switch in the inspector, on by default): the file is saved, then gofmt's edits from gopls are applied and saved again.
- Project window shell per the Main mock: a toolbar (sidebar toggle, Run/Stop, Debug and Profile drawn disabled, run target, environment and Go version, gopls/Go/platform status pill, search opening the Command Palette, inspector toggle); a sidebar with Files, Symbols and Tests tabs; and an inspector with the file's outline, Go module facts and format/imports-on-save switches (View > Toggle Inspector, ⌥⌘0).
- Repository scaffold.
- `internal/rpc`: LSP base-protocol framing with size limits, strict header validation, fuzz test and benchmark.
- `internal/toolchain` and `gobid doctor`: locate go, gopls and dlv (GOBIN, GOPATH/bin, PATH) and report versions.
- `internal/ipc`: private unix socket (0700 directory, 0600 socket), single-instance lock, stale-socket recovery,
  peer-UID check and a versioned per-channel handshake.
- `internal/lsp`: gopls broker with request-id translation, cancellation, server-request routing, UTF-16 aware document
  tracking and restart with document replay; per-workspace registry; byte-splice id rewriting; `fakelsp` test server.
- `internal/daemon` and `gobid serve`: serve the `lsp` channel; untrusted workspaces run gopls with `GOTOOLCHAIN=local`.
- UI mockups (Edit, Debug, Profile, Environments, Go toolchains, Welcome, New Project, Workspace trust) in `docs/artifact/`.

- `internal/langsvc` and `gobid langserver`: built-in JSON (strict syntax diagnostics, formatting, outline) and
  Markdown (outline, safe HTML preview) language service, served through the same broker as gopls.
- Handshake `language` field and per-language servers in the registry and daemon; unsupported languages are refused.
- Mockups: JSON editing, Markdown preview, menu bar, Settings (Editor, Languages).

- `ui-macos/`: Swift package with a TextKit 2 editor window that shows diagnostics from gobid for Go, JSON and
  Markdown files; LSP client, frame decoder and incremental line index; `gobi-probe`, `gobi-bench`, `make-app.sh`.
- Spike findings in `docs/architect/ui-macos-spike.md`: layout setup that keeps a 100k-line file at 15 ms to open and
  1.7 ms per keystroke.

- `ui-macos/`: syntax colouring for Go, JSON and Markdown (per-line lexers, incremental `SyntaxIndex`, lazy TextKit 2
  rendering attributes), a line-number gutter, shared `GobiEditor` library, mouse, scroll, paint and typing checks in
  `GobiApp --selftest`, and `--snapshot` PNGs. Measured and written up in `docs/architect/ui-macos-spike.md`, including
  the scroller-jump performance cliff and its fix.

- `ui-macos/`: `EditorClipView` maps large scroll jumps to text positions (a 880 ms jump becomes 4 ms and keystrokes after
  it stay at 3.7 ms instead of 205 ms); `gobi-check` verification harness; `scripts/make-fixtures.py`; instructions for the
  remaining editor fixes in `docs/implement/ui-macos-fixes.md`.

- `ui-macos/`: find in file (own find bar, Edit > Find, Find Next, Find Previous, Use Selection for Find); files with a line over 550,000 characters open read-only with a notice; the scroller thumb now moves the text while dragging (throttled live jumps); `gobi-check scrollthrough`; mockups for the find bar and the read-only notice.

- `ui-macos/`: IDE shell. Welcome window (Open…, recent projects), project window with a file explorer beside the editor, workspace trust dialog (Trust and Open / Open in Restricted Mode / Cancel, optional parent folder), project kind (workspace, module, folder) in the title, trust passed to gobid. File > Open (⌘O) takes a folder, go.mod, go.work or a single file. `GobiApp FOLDER --selftest` checks the explorer and opening a file. Pure model (`ProjectKind`, `FileTree`, `RecentProjects`, `TrustList`) with tests.

- `ui-macos/`: editor tabs in the project window (open, switch, close with ⌘W, next/previous with ⇧⌘] and ⇧⌘[, middle-click closes), unsaved-changes dot and window edited mark, File > Save (⌘S), save prompts on closing a tab or window. Pure `TabStrip` model with tests; project self-test checks tabs, dirty state and save (`--allow-writes`). Several files open at once as tabs: select them in the explorer (shift/command-click) or choose them in File > Open.
- `internal/project` and the `control` channel: `project/new` (templates cli, library, http, empty, workspace; name, location, module path, Go version, `git init` on master, README and `.gitignore`), `project/open` (kind and module path), `project/clone` (user's `git`; only https, ssh, git and scp-style URLs; ext:: and local paths refused), `project/import` (adds `go.mod`, module path from the git remote or folder name). A project is never written into a folder that already has files; `go` runs with `GOTOOLCHAIN=local`.

- `ui-macos/`: New Project (⇧⌘N), Clone Repository (⇧⌘K) and Import Existing Code dialogs, also on the Welcome window; they call gobid's `project/*` requests through `ControlClient`. A project you create is trusted automatically; a clone or import still asks. Form checks in `ProjectForm` with tests; `gobi-check project DIR` exercises the requests against a real gobid. Mockup board for the Clone and Import dialogs.

- `ui-macos/`: at launch the newest recent project reopens (in Restricted Mode, without a question, when it was never trusted). The Welcome window shows when there is no recent project or Option is held while opening the app.
- `ui/macos/`: app icon (the G as the sun over dunes). `Resources/AppIcon.svg` is the source; `scripts/make-icon.swift` renders the iconset and `make-app.sh` packs it into `Gobi.app`. The other candidates stay in `Resources/icon-candidates/`.

- `ui/macos/`: File > Open Recent (ten newest projects, same-name folders told apart by their parent, Clear Menu); several files dropped on the Dock icon or passed to `open` open as tabs of the project that holds them, reopening a recent project when needed; the Welcome window shows the app icon.

- `project/new` options: sample test, scaffold (README, .gitignore, .env.example), add to an existing go.work; `project/preview` lists the files `project/new` would write (shared plan, tested to match the disk). The CLI and HTTP templates now have testable code.
- `ui/macos/`: the Welcome window follows its mock: sidebar with icon, version and Go status, four action rows with subtitle and shortcut, drop zone for a folder; recent projects with search, go.mod and go.work · n modules badges, Restricted chip and git branch; "Show this window when Gobi launches" (off by default, so the newest project reopens) and "Clear recent…". `GobiApp --selftest-welcome` checks and paints it.

- Mockups: terminal panel (terminal tabs, new, split, kill, shell menu, Terminal menu items) and the Restricted Mode state for it, on the canvas and in `docs/artifact/`.

- `ui/macos/`: New Project window follows its mock: grouped template list with descriptions (gRPC and custom templates are shown but unavailable for now), name, location, module path, Go version, environment (local only until environments exist), the four options and a "Will create" list that gobid computes (`project/preview`). `GobiApp --selftest-newproject` checks it against gobid and paints it.

- `ui/macos/`: the workspace trust question is its own window as in the mock (icon, explanation, what Restricted Mode keeps and turns off, "Also trust projects in ~/…", Cancel, Open in Restricted Mode, Trust and Open). `GobiApp --selftest-trust` checks and paints it.

- `ui/macos/`: the project window gets the mock's regions: breadcrumb under the tabs, a bottom panel with the seven tabs (Problems works, with severity icons, `file:line · source`, click to jump; the others say what comes later; View > Toggle Bottom Panel will use `toggleBottomPanel`), and a status bar with the git branch, gopls state, caret, encoding, line ending and Go version. A file now opens with the caret at its top.

- `internal/pty` and the `pty` channel: a login shell on a pseudo-terminal per connection, started in the project folder, with resize and exit code; refused for a workspace that is not trusted.

- `ui/macos/`: the menu bar follows the Menus mock: Gobi, File, Edit, View, Go, Run, Debug, Window, Help with the mock's items and shortcuts, built from `MenuSpec` (tested against a transcription of the mock). Items whose feature is not built yet are shown disabled. New commands: Close Project, Save All, Reveal in Finder, Toggle Sidebar, Toggle Bottom Panel, Enter Full Screen, Minimize, Zoom, Bring All to Front. `gobi-check terminal DIR` checks the terminal client against gobid.

- `ui/macos/`: the Terminal tab of the bottom panel: one shell per tab on gobid's `pty` channel, new, kill, clear and shell menu, a Restricted Mode notice with "Trust Project…" (which reopens the project trusted). Drawn by SwiftTerm 1.5.1 (MIT), the only third-party package, imported by the app shell only. `GobiApp FOLDER --selftest-terminal` checks it end to end.

- `ui/macos/`: right-click menus for the editor, the explorer and the tabs, from the new Context menus mock and the GoLand project-view menu as reference. Live now: Go to Definition, Format Document, Cut, Copy, Paste, Select All, Copy Path (absolute, from project root, file name), Reveal in Finder, Jump to Source (F4 too), Close, Close Others, Close Tabs to the Right, and Go Mod Tidy and Download Go Modules (run in the Terminal, in the go.mod's folder, trusted projects only). The rest are shown disabled until their features exist.
- `ui/macos/`: Go to Definition (F12) and Format Document (⌥⇧F) through gopls, from the menu bar and the right-click menu; the format is one undo step and is dropped if the text changed meanwhile. `LSPResults` reads definition, completion, formatting and hover answers; completion and hover are read but not shown yet.
- `ui/macos/`: Help > Keyboard Shortcuts lists every shortcut from the same data the menus use; `Shortcut` reads the mock's notation; the self-test checks that every live menu item carries its key.
- `ui/macos/`: explorer file icons by type (GO, test, go.mod, go.sum, go.work, Markdown, YAML, JSON, TOML, Makefile, .gitignore, .env, shell, Dockerfile, proto, SQL, images) as coloured badges and symbols.

- `ui/macos/`: the terminal and explorer follow the new reference images. Terminal tabs are pills with an accent outline and a close mark, with the new and menu buttons right beside them (split and kill live in the menu); the terminal takes a slate background and a softer ANSI palette (`TerminalPalette`, with a light version, switching with the appearance). Explorer icons: grey outline folders, a solid cyan GO badge, outlined pages with a small letter for go.mod, .env, YAML and similar, bare glyphs for JSON and Markdown, in softer colours. The Terminal and Context menus mocks were updated first.

- `internal/runner` and the `run` channel: `go run`, `go test` (results per test from `-json`), `go vet` and `go build` for a trusted project, streamed output, stop, exit code; requests are validated before anything runs. Mocks for the Tests and Output panels.

- `ui/macos/`: Run (⌘R), Run Tests (⌘U) and Run Test at Cursor (⌥⌘U) in the Run menu, on gobid's `run` channel. The Tests tab shows counts, time, the package and test tree and each failure's message, with Run Failed and Run All; the Output tab shows the command, the streamed text (stderr tinted), the exit state and time, with Stop and Clear. Run picks the open file's folder when it is `package main`, else the project's main package. Unsaved tabs are saved first. A project that is not trusted does not run code and says so. `GobiApp FOLDER --selftest-run` checks all of it against the real `go`.

- `ui/macos/`: code help through gopls. Completion popup (opens after a dot or once an identifier begins, ⌃Space, narrows as you type, ↑↓ Tab Return Esc; `CompletionList` ranks prefix matches first); hover (documentation of what the pointer rests on, after a pause); Find References (⇧F12; one result opens at once, several are offered in a menu); Rename Symbol (F2, every file the rename touches, one undo step in open tabs); Organize Imports (⌃⌥O); Code Actions (⌘.). All also in the right-click menu. Checked against the real gopls in `--selftest-codehelp`.

- `ui/macos/`: quick open on one panel: Go to File (⌘P), Command Palette (⇧⌘P, every live menu command with its menu and shortcut), Go to Symbol in File (⇧⌘O) and in Workspace (⌘T) through gopls. `Fuzzy` ranks matches (name prefix, name contains, letters in order with word-start bonus).

### Fixed
- After an update the new app kept using the old gobid, because the daemon outlives the app that started it, so fixes in gobid (such as the PATH fix) did not take effect until the old daemon was killed by hand. The first time the app connects it now compares the daemon's start time with the time the bundled `gobid` file was written, and when the daemon is older it asks it to stop and starts the new one. A daemon that is newer is never touched.
- Setup said `go` was missing although it is installed: an app opened from Finder or the Dock gets only the system `PATH`, so `/usr/local/go/bin` (the Go installer) and `/opt/homebrew/bin` (Homebrew) were not searched. gobid now adds those, the directories listed in `/etc/paths` and `/etc/paths.d`, `/usr/local/bin` and `~/go/bin` to its `PATH` at start, after the entries already there, so go, gopls, dlv and git are found the same way as in a terminal.
- Right-clicking in the Explorer did nothing in a project with no files yet (and below the last row of any project): the menu was only offered for a row. A click on empty space now gives the menu of the project folder.
- The first character of every line (`p` of package, `i` of import, `f` of func) was cut off after jumping to a line: revealing a caret near the left edge scrolled the editor sideways by about 14 pt. A small sideways offset is now taken back to the left edge.
- Find in Files no longer follows symbolic links, so a link inside the project cannot expose a file outside it.
- The git program from the handshake is now per session; a later connection no longer changes the program used by other sessions.
- Remote addresses and git error messages hide the password of `https://user:password@host` URLs.
- Profile capture no longer overwrites an existing `.pprof` file; it fails with an "already exists" error.
- Wire protocol doc: the `dap` channel is framed DAP JSON, not a translated binary channel.
- Auto save (after a delay, and on focus loss) no longer overwrites a file that changed on disk: it compares the disk with what was read, leaves the file alone and lets the Reload from Disk / Keep Mine notice ask (also while a restored-buffer notice is open). Git operations that rewrite files (discard, reset, stash, merge, pull, checkout, rebase and the like) cancel pending auto saves and afterwards check open buffers. An explicit save (⌘S, Save All) still overwrites after Keep Mine.
- Closing a project window with several edited tabs is all-or-nothing: every question is asked first, Cancel on any leaves the window, tabs, kept buffers and disk watchers as they were, and only then are the saves and discards applied.
- Changes on disk are also recognised by file identity (inode) and, after a file-system event or when a kept buffer is restored, by a content digest (FNV-1a 64) when time and size are equal. The 10 s poll does not read files. Kept buffers written before this change still load.
- Kept (recovery) buffers are private: folders 0700, files 0600 written through a temporary file and rename; a failed write shows in the status bar; at app start records of files that are gone, older than 30 days or unreadable are removed; text of files that look like secrets (`.env*`, `*.pem`, `*.key`, `id_rsa*`, `credentials*`, `*.p12`) is never kept or restored.
- Passwords in remote addresses (`https://user:token@host/…`) are removed from the Manage Remotes list and from git error text shown in the UI (defence in depth next to the core's own redaction).
- Shortcuts customised under the menu item names of the previous menu bar (Debug menu items, Edit > Find > Find in Files…, Window > Show Next/Previous Tab) are moved to the current names once at launch.
- Feature self-tests (`--selftest-NAME`) no longer open the folder argument as a real project as well (which restored a session, asked about trust and started the file watcher).
- Typing in a large file took about 110 ms per key because completion copied the whole text on every keystroke; it now reads only the identifier before the caret (about 3 ms on a 100k-line file).
- The built-in self-tests no longer leave their changes behind in the app's preferences (editor settings, terminal shell, toolchain and breakpoint choices): `exit` skipped their clean-up, so they now run it before leaving.
- A branch that is not the current one lost its first letter in the branch list.
- Run no longer stops with "Go X is not installed" in Auto mode while the installed Go versions are still loading, or when go.mod asks for a Go that is not installed; only a pinned version that is gone stops a run.
- `ui/macos/`: the bottom panel tabs and the terminal strip are easier to tell apart: tabs have room around their names, the current one has an accent underline and bolder text, the new-terminal and menu buttons are separate square buttons with a hover highlight and a divider before them. The self-test checks the spacing and that exactly one tab is current.
- `ui/macos/`: a menu item built with a method named `perform` crashed when chosen, because the name collides with `NSObject.perform(_:)`.
- `ui/macos/`: the project window no longer shrinks itself to the layout's fitting size (a holding priority above Auto Layout's window priority did it), and a saved window frame that is too small is ignored.
- `ui/macos/`: the tabs were never visible. The tab strip was a stack used as a scroll view's document view without constraints, so every tab had size 0 by 0. It is pinned now, has a background of its own with a hairline, and the project self-test checks that each tab is drawn with a real size (and writes a window snapshot with `--snapshot`).
- `ui-macos/` and `core/`: a lone `\r` is a line break in `LineIndex`, `lsp` text sync and `langsvc` positions, as the protocol defines.
- `ui-macos/`: `GobiApp --selftest` and `gobi-check` run quietly (no window, focus change or Dock icon); `--visible` shows the window.
- `ui-macos/`: syntax colours no longer go stale or sit at the wrong offset after an edit (closing `/* */`, typing in
  front of a keyword, replacing the text). TextKit ran the colouring validator while it was still synchronising the edit
  and then shifted the colours just written by the edit's length; the editor now recolours the changed lines in the
  viewport once the edit is fully processed (`EditorContentStorage`, `SyntaxHighlighter.recolourAfterEdit`).
- `ui-macos/`: `gobi-check highlight` read a neighbouring run's colour for uncoloured text; it now checks the run that
  contains the offset, checks that token colours line up with the tokens, and writes PNGs of the editor with `--png-dir`.
- `ui-macos/`: a diagnostic underline no longer removes the syntax colour of the text under it (underlines now add and
  remove only their own rendering attributes through the shared `DiagnosticUnderlines`).
- `ui-macos/`: paint measurements (self-test, `gobi-bench`, `gobi-check`) use `flushPendingPaint()` (`CATransaction.flush`)
  instead of `displayIfNeeded()`, which paints nothing here; the self-test checks the gutter is painted per keystroke.
- `ui-macos/`: an LSP request that times out no longer leaves its pending entry behind; a late response is dropped.
- `ui-macos/`: VoiceOver line queries (insertion-point line, line for index, range for line) are answered from `LineIndex`
  by `EditorTextView`; the 100k-line file went from 7.9 s to under 0.01 ms for the caret line, and keystrokes after the
  queries from 220 ms to 3.8 ms.
- `ui-macos/`: lines over 20,000 characters are not syntax coloured (their keystroke cost drops from about 13 s to about 150 ms
  on a 1 MB line), and the status line says so.
- `ui-macos/`: dragging the scroller thumb no longer lays out every place the drag passes. Big jumps are deferred until the
  drag ends and applied once (trade-off: the text does not follow the thumb while dragging). Keystrokes after a full drag of
  a 100k-line file go from 10.4 ms to 2.1 ms, and memory growth from +139 MB to +26 MB.
- `ui-macos/`: `GobiApp FILE --selftest` exits with code 1 at once when FILE cannot be read, instead of waiting forever.

### Changed
- The window toolbar is redrawn in the IntelliJ style (mock updated): flat icon buttons without capsules, project and branch on the left, the run configuration with a green Run, Debug and Profile in the middle, then environment and Go version, and search and the inspector toggle on the right. The gopls status moved out of the toolbar (the status bar shows it).
- Layers made explicit. The Swift package is split into `GobiModel` (pure logic, no imports), `GobiClient` (gobid connection), `GobiEditor` (AppKit editor) and `GobiApp`; `scripts/check-layers.sh` enforces the imports. The Go core is ordered as foundation, services, transport, composition and entry point; `internal/layers` enforces the imports. See `docs/architect/layers.md` and the diagram `docs/diagram/gobi-layers.html`.
- The macOS UI moved from `ui-macos/` to `ui/macos/`, so `ui/windows/` and `ui/linux/` can sit beside it. Older entries below keep the old name.
- The handshake and the control channel are binary now (protobuf wire format, hand-coded in `internal/wire` and `GobiClient/Wire.swift`, no dependency). A JSON handshake is refused with a reply that says so. The LSP channel still carries JSON-RPC because gopls speaks it and the broker passes the bytes through. Both sides test the same golden bytes; the wire parser has a fuzz test. Field layout in `docs/architect/wire-protocol.md`.
- `gobid` with no arguments now serves instead of printing usage.

[Unreleased]: https://github.com/vinhduy11/gobi/compare/v0.1.5...HEAD
[0.1.5]: https://github.com/vinhduy11/gobi/compare/v0.1.4...v0.1.5
[0.1.4]: https://github.com/vinhduy11/gobi/compare/v0.1.3...v0.1.4
[0.1.3]: https://github.com/vinhduy11/gobi/compare/v0.1.2...v0.1.3
[0.1.2]: https://github.com/vinhduy11/gobi/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/vinhduy11/gobi/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.11...v0.1.0
[0.1.0-alpha.11]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.10...v0.1.0-alpha.11
[0.1.0-alpha.10]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.9...v0.1.0-alpha.10
[0.1.0-alpha.9]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.8...v0.1.0-alpha.9
[0.1.0-alpha.8]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.7...v0.1.0-alpha.8
[0.1.0-alpha.7]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.6...v0.1.0-alpha.7
[0.1.0-alpha.6]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.5...v0.1.0-alpha.6
[0.1.0-alpha.5]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.4...v0.1.0-alpha.5
[0.1.0-alpha.4]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.3...v0.1.0-alpha.4
[0.1.0-alpha.3]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.2...v0.1.0-alpha.3
[0.1.0-alpha.2]: https://github.com/vinhduy11/gobi/compare/v0.1.0-alpha.1...v0.1.0-alpha.2
[0.1.0-alpha.1]: https://github.com/vinhduy11/gobi/releases/tag/v0.1.0-alpha.1
