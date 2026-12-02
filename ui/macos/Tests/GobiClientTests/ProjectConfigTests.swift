import Testing
@testable import GobiClient

@Suite("Project config (.gobi/settings.json)")
struct ProjectConfigTests {
    @Test func roundTripsEveryField() {
        var config = ProjectConfig()
        config.theme = "a=1\nb=2"; config.editor = "fontSize=14"; config.toolchain = "pinned|1.25.1"; config.activeEnvironment = "staging"
        #expect(ProjectConfig.decode(config.encoded()) == config)
    }

    @Test func brokenTextReadsAsNilAndUnknownKeysAreIgnored() {
        #expect(ProjectConfig.decode("not json") == nil)
        #expect(ProjectConfig.decode("") == nil)
        #expect(ProjectConfig.decode(#"{"version":1,"toolchain":"auto|","future":true}"#)?.toolchain == "auto|")
    }

    @Test func theTextIsStableAndReadable() {
        var config = ProjectConfig()
        config.toolchain = "auto|"
        #expect(config.encoded() == "{\n  \"toolchain\" : \"auto|\",\n  \"version\" : 1\n}\n")
        #expect(ProjectConfig.ignoreFileText == "*\n")
        #expect(ProjectConfig.relativePath == ".gobi/settings.json")
    }
}
