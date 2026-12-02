import Testing
@testable import GobiModel

@Suite("Tab strip")
struct TabStripTests {
    @Test func openingAddsATabAndActivatesIt() {
        var tabs = TabStrip()
        tabs.open("/a.go")
        tabs.open("/b.go")
        #expect(tabs.paths == ["/a.go", "/b.go"])
        #expect(tabs.active == "/b.go")
    }

    @Test func openingAnOpenFileOnlyActivatesIt() {
        var tabs = TabStrip()
        tabs.open("/a.go")
        tabs.open("/b.go")
        tabs.open("/a.go")
        #expect(tabs.paths == ["/a.go", "/b.go"])
        #expect(tabs.active == "/a.go")
    }

    @Test func closingTheActiveTabActivatesItsRightNeighbourThenTheLeft() {
        var tabs = TabStrip()
        for path in ["/a", "/b", "/c"] { tabs.open(path) }
        tabs.select("/b")
        tabs.close("/b")
        #expect(tabs.active == "/c")
        tabs.close("/c")
        #expect(tabs.active == "/a")
        tabs.close("/a")
        #expect(tabs.active == nil)
        #expect(tabs.paths.isEmpty)
    }

    @Test func closingAnInactiveTabKeepsTheActiveOne() {
        var tabs = TabStrip()
        for path in ["/a", "/b", "/c"] { tabs.open(path) }
        tabs.close("/a")
        #expect(tabs.active == "/c")
        #expect(tabs.paths == ["/b", "/c"])
    }

    @Test func nextAndPreviousWrapAround() {
        var tabs = TabStrip()
        for path in ["/a", "/b", "/c"] { tabs.open(path) }
        tabs.selectNext()
        #expect(tabs.active == "/a")
        tabs.selectPrevious()
        #expect(tabs.active == "/c")
    }

    @Test func nextOnAnEmptyStripDoesNothing() {
        var tabs = TabStrip()
        tabs.selectNext()
        #expect(tabs.active == nil)
    }

    @Test func selectingAnUnknownPathChangesNothing() {
        var tabs = TabStrip()
        tabs.open("/a")
        tabs.select("/zzz")
        #expect(tabs.active == "/a")
    }

    @Test func dirtyMarksFollowThePathAndClearOnClose() {
        var tabs = TabStrip()
        tabs.open("/a")
        tabs.setDirty("/a", true)
        #expect(tabs.isDirty("/a"))
        #expect(tabs.dirtyPaths == ["/a"])
        tabs.close("/a")
        #expect(tabs.dirtyPaths.isEmpty)
        tabs.open("/a")
        #expect(!tabs.isDirty("/a"))
    }
}

@Suite("Tab labels, preview and recent order")
struct TabManagementTests {
    @Test func tabsWithTheSameNameGetTheirFolder() {
        var tabs = TabStrip()
        for path in ["/p/a/x.sql", "/p/b/x.sql", "/p/y.go"] { tabs.open(path) }
        #expect(tabs.labels == [TabLabel(name: "x.sql", hint: "a"), TabLabel(name: "x.sql", hint: "b"), TabLabel(name: "y.go", hint: "")])
    }

    @Test func theHintGrowsUntilEveryTabIsTold() {
        var tabs = TabStrip()
        for path in ["/p/a/m/x.sql", "/p/b/m/x.sql", "/p/c/x.sql"] { tabs.open(path) }
        #expect(tabs.labels.map(\.hint) == ["a/m", "b/m", "c"])
    }

    @Test func aPreviewIsReplacedAndAnEditOrAnOpenKeepsIt() {
        var tabs = TabStrip()
        tabs.open("/p/keep.go")
        tabs.open("/p/one.go", preview: true)
        #expect(tabs.previewPath == "/p/one.go" && tabs.isPreview("/p/one.go"))
        tabs.open("/p/one.go", preview: true)
        #expect(tabs.paths == ["/p/keep.go", "/p/one.go"] && tabs.previewPath == "/p/one.go")
        tabs.close("/p/one.go")
        #expect(tabs.previewPath == nil)
        tabs.open("/p/two.go", preview: true)
        tabs.open("/p/two.go")                       // opened for real: no longer a preview
        #expect(tabs.previewPath == nil)
        tabs.open("/p/three.go", preview: true)
        tabs.setDirty("/p/three.go", true)           // an edit keeps it
        #expect(tabs.previewPath == nil)
        tabs.open("/p/four.go", preview: true)
        tabs.open("/p/keep.go", preview: true)       // an open tab is not demoted to a preview
        #expect(tabs.previewPath == "/p/four.go")
        tabs.promote("/p/four.go")
        #expect(tabs.previewPath == nil)
    }

    @Test func aRenamedPreviewStaysAPreview() {
        var tabs = TabStrip()
        tabs.open("/p/a.go", preview: true)
        tabs.replace("/p/a.go", with: "/p/b.go")
        #expect(tabs.previewPath == "/p/b.go")
    }

    @Test func recentPathsListTheLatestFirst() {
        var tabs = TabStrip()
        for path in ["/p/a", "/p/b", "/p/c"] { tabs.open(path) }
        tabs.select("/p/a")
        #expect(tabs.recentPaths == ["/p/a", "/p/c", "/p/b"])
        tabs.close("/p/c")
        #expect(tabs.recentPaths == ["/p/a", "/p/b"])
    }
}
