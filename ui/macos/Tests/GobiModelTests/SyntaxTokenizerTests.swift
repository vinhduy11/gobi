import Testing
@testable import GobiModel

/// Tokenizes one line and returns "kind:text" pairs, which read better in failures than offsets.
private func lex(_ source: String, _ language: SyntaxLanguage = .go, state: LexState = .normal) -> (tokens: [String], end: LexState) {
    let units = Array(source.utf16)
    let result = tokenizeLine(units, state: state, language: language)
    return (result.tokens.map { token in
        let slice = units[Int(token.start) ..< Int(token.start + token.length)]
        return "\(token.kind):\(String(decoding: slice, as: UTF16.self))"
    }, result.end)
}

@Suite("Go tokenizer")
struct GoTokenizerTests {
    @Test func keywordsAndBuiltins() {
        #expect(lex("func main() { return }").tokens == ["keyword:func", "keyword:return"])
        #expect(lex("var n int = len(s)").tokens == ["keyword:var", "builtin:int", "builtin:len"])
        #expect(lex("ok := x == nil || true").tokens == ["builtin:nil", "builtin:true"])
    }

    @Test func wordsContainingKeywordsAreNotKeywords() {
        #expect(lex("iffy format funcs returned integer").tokens.isEmpty)
        #expect(lex("tiếng := 1").tokens == ["number:1"])
    }

    @Test func stringsRunesAndEscapes() {
        #expect(lex(#"x := "a\"b" + 'c'"#).tokens == [#"string:"a\"b""#, "character:'c'"])
        #expect(lex(#"'\''"#).tokens == [#"character:'\''"#])
        #expect(lex(#"u := "http://example.com""#).tokens == [#"string:"http://example.com""#])
    }

    @Test func anUnterminatedStringEndsAtTheEndOfTheLine() {
        let result = lex(#"s := "abc"#)
        #expect(result.tokens == [#"string:"abc"#] && result.end == .normal)
    }

    @Test func lineComments() {
        #expect(lex("// whole line").tokens == ["comment:// whole line"])
        #expect(lex("x++ // trailing").tokens == ["comment:// trailing"])
    }

    @Test func blockCommentsAcrossLines() {
        let first = lex("/* a */ b /* c")
        #expect(first.tokens == ["comment:/* a */", "comment:/* c"] && first.end == .blockComment)
        let second = lex(" still */ return", state: .blockComment)
        #expect(second.tokens == ["comment: still */", "keyword:return"] && second.end == .normal)
        let middle = lex("only comment", state: .blockComment)
        #expect(middle.tokens == ["comment:only comment"] && middle.end == .blockComment)
    }

    @Test func rawStringsAcrossLines() {
        let first = lex("s := `abc")
        #expect(first.tokens == ["string:`abc"] && first.end == .rawString)
        let second = lex("def` + x", state: .rawString)
        #expect(second.tokens == ["string:def`"] && second.end == .normal)
        #expect(lex("`one` + `two`").tokens == ["string:`one`", "string:`two`"])
    }

    @Test func numbers() {
        let source = "0x1F 3.14 1e-9 0b101 12_000 .5 2i 1.5e+3"
        #expect(lex(source).tokens == ["number:0x1F", "number:3.14", "number:1e-9", "number:0b101", "number:12_000", "number:.5", "number:2i", "number:1.5e+3"])
        #expect(lex("x1 := a.b").tokens.isEmpty)
    }

    @Test func emptyAndWhitespaceLinesKeepTheState() {
        #expect(lex("").end == .normal)
        #expect(lex("   \t", state: .rawString).end == .rawString)
        #expect(lex("", state: .blockComment).end == .blockComment)
    }

    @Test func offsetsAreRelativeToTheLineAndCountUTF16Units() {
        let units = Array("😀 := \"é\"".utf16)   // the emoji is two UTF-16 units
        let found = tokenizeLine(units, state: .normal, language: .go).tokens
        #expect(found.count == 1 && found[0].start == 6 && found[0].length == 3)
    }
}

@Suite("JSON and Markdown tokenizers")
struct DataLanguageTokenizerTests {
    @Test func jsonKeysValuesAndLiterals() {
        let source = #"{"name": "x", "n": -1.5e3, "ok": true, "z": null}"#
        #expect(lex(source, .json).tokens == [
            #"key:"name""#, #"string:"x""#, #"key:"n""#, "number:-1.5e3", #"key:"ok""#, "builtin:true", #"key:"z""#, "builtin:null",
        ])
    }

    @Test func jsonKeyWithSpaceBeforeColon() {
        #expect(lex(#""a" : 1"#, .json).tokens == [#"key:"a""#, "number:1"])
    }

    @Test func markdownHeadingsMarkersAndInlineCode() {
        #expect(lex("## Title", .markdown).tokens == ["heading:## Title"])
        #expect(lex("#hashtag", .markdown).tokens.isEmpty)
        #expect(lex("- item with `code` here", .markdown).tokens == ["marker:-", "code:`code`"])
        #expect(lex("12. numbered", .markdown).tokens == ["marker:12."])
    }

    @Test func markdownFencedCodeBlocks() {
        let open = lex("```go", .markdown)
        #expect(open.tokens == ["comment:```go"] && open.end == .fencedCode)
        let inside = lex("# not a heading", .markdown, state: .fencedCode)
        #expect(inside.tokens == ["code:# not a heading"] && inside.end == .fencedCode)
        let close = lex("```", .markdown, state: .fencedCode)
        #expect(close.tokens == ["comment:```"] && close.end == .normal)
    }
}

@Suite("Go directive colour")
struct GoDirectiveColourTests {
    @Test func aDirectiveCommentIsAnAnnotationLikeJetBrainsDrawsOne() {
        #expect(lex("//go:generate stringer -type=Kind").tokens == ["annotation://go:generate stringer -type=Kind"])
        #expect(lex("\t//go:noinline").tokens == ["annotation://go:noinline"])
        #expect(lex("//go:build linux && amd64").tokens == ["annotation://go:build linux && amd64"])
    }

    @Test func anOrdinaryCommentOrATrailingOneStaysAComment() {
        #expect(lex("// go:generate is how it works").tokens == ["comment:// go:generate is how it works"])
        #expect(lex("x := 1 //go:noinline").tokens == ["number:1", "comment://go:noinline"])
    }
}

@Suite("SQL, shell and Dockerfile tokenizers")
struct ScriptTokenizerTests {
    @Test func sqlKeywordsAreCaseInsensitiveAndWholeWords() {
        #expect(lex("SELECT id, name FROM users WHERE id = 42;", .sql).tokens == ["keyword:SELECT", "keyword:FROM", "keyword:WHERE", "number:42"])
        #expect(lex("select * from selected_rows", .sql).tokens == ["keyword:select", "keyword:from"])
        #expect(lex("name varchar(20) not null", .sql).tokens == ["builtin:varchar", "number:20", "keyword:not", "builtin:null"])
    }

    @Test func sqlStringsAndComments() {
        #expect(lex("WHERE n = 'it''s' -- why", .sql).tokens == ["keyword:WHERE", "string:'it''s'", "comment:-- why"])
        #expect(lex("SELECT 1 /* a */ + 2", .sql).tokens == ["keyword:SELECT", "number:1", "comment:/* a */", "number:2"])
        let open = lex("/* start", .sql)
        #expect(open.tokens == ["comment:/* start"] && open.end == .blockComment)
        let close = lex("end */ SELECT", .sql, state: .blockComment)
        #expect(close.tokens == ["comment:end */", "keyword:SELECT"] && close.end == .normal)
    }

    @Test func shellKeywordsVariablesAndComments() {
        #expect(lex("if [ -f $FILE ]; then echo \"${HOME}\"; fi", .shell).tokens == ["keyword:if", "property:$FILE", "keyword:then", "builtin:echo", #"string:"${HOME}""#, "keyword:fi"])
        #expect(lex("cd /tmp # go there", .shell).tokens == ["builtin:cd", "comment:# go there"])
        #expect(lex("echo $# a#b 'x # y'", .shell).tokens == ["builtin:echo", "property:$#", "string:'x # y'"])
        #expect(lex("docker-compose up", .shell).tokens.isEmpty)
    }

    @Test func dockerfileInstructionsOnlyAtTheStartOfALine() {
        #expect(lex("FROM golang:1.26 AS build", .dockerfile).tokens == ["keyword:FROM", "number:1.26", "keyword:AS"])
        #expect(lex("RUN go build -o /app && echo run", .dockerfile).tokens == ["keyword:RUN"])
        #expect(lex("  copy . /src", .dockerfile).tokens == ["keyword:copy"])
        #expect(lex("# FROM ignored", .dockerfile).tokens == ["comment:# FROM ignored"])
        #expect(lex(#"CMD ["app", "--port=$PORT"]"#, .dockerfile).tokens == ["keyword:CMD", #"string:"app""#, #"string:"--port=$PORT""#])
    }
}

@Suite("JavaScript, TypeScript, CSS and HTML tokenizers")
struct WebTokenizerTests {
    @Test func javascriptKeywordsNumbersAndComments() {
        #expect(lex("const x = 42; // note", .javascript).tokens == ["keyword:const", "number:42", "comment:// note"])
        #expect(lex("function f(a) { return a ?? null }", .javascript).tokens == ["keyword:function", "keyword:return", "builtin:null"])
        #expect(lex(#"s = "it's" + 'x' + 0x1F"#, .javascript).tokens == [#"string:"it's""#, "string:'x'", "number:0x1F"])
        #expect(lex("format iffy $el", .javascript).tokens.isEmpty)
    }

    @Test func javascriptTemplateStringsRunOverLines() {
        let open = lex("let s = `a", .javascript)
        #expect(open.tokens == ["keyword:let", "string:`a"] && open.end == .rawString)
        let close = lex("b ${x}` + 1", .javascript, state: .rawString)
        #expect(close.tokens == ["string:b ${x}`", "number:1"] && close.end == .normal)
    }

    @Test func typescriptAddsTypes() {
        #expect(lex("interface Foo { readonly id: number }", .typescript).tokens == ["keyword:interface", "keyword:readonly", "builtin:number"])
        #expect(lex("type A = string | null", .typescript).tokens == ["keyword:type", "builtin:string", "builtin:null"])
    }

    @Test func cssPropertiesValuesAndSelectors() {
        #expect(lex("color: #fff; margin: 10px 0.5em !important;", .css).tokens == ["key:color", "number:#fff", "key:margin", "number:10px", "number:0.5em", "keyword:!important"])
        #expect(lex("a:hover { color: red }", .css).tokens == ["key:color"])
        #expect(lex("@media (max-width: 600px) {", .css).tokens == ["keyword:@media", "number:600px"])
        #expect(lex(".card > #main {", .css).tokens == ["typeName:.card", "constant:#main"])
        #expect(lex(#"content: "x"; --gap: 4px;"#, .css).tokens == ["key:content", #"string:"x""#, "key:--gap", "number:4px"])
        let open = lex("/* start", .css)
        #expect(open.tokens == ["comment:/* start"] && open.end == .blockComment)
        #expect(lex("end */ a {", .css, state: .blockComment).tokens == ["comment:end */"])
    }

    @Test func htmlTagsAttributesEntitiesAndComments() {
        #expect(lex(#"<div class="a" id=b>text &amp; more</div>"#, .html).tokens == ["keyword:div", "property:class", #"string:"a""#, "property:id", "constant:&amp;", "keyword:div"])
        #expect(lex("<!DOCTYPE html>", .html).tokens == ["keyword:<!DOCTYPE html>"])
        #expect(lex("<p>a < b</p>", .html).tokens == ["keyword:p", "keyword:p"])
        #expect(lex("x <!-- hi --> y", .html).tokens == ["comment:<!-- hi -->"])
        let open = lex("<!-- start", .html)
        #expect(open.tokens == ["comment:<!-- start"] && open.end == .blockComment)
        #expect(lex("end --> <b>", .html, state: .blockComment).tokens == ["comment:end -->", "keyword:b"])
    }

    @Test func anHtmlTagCanSpanLines() {
        let first = lex("<input", .html)
        #expect(first.tokens == ["keyword:input"] && first.end == .rawString)
        let middle = lex(#"  type="text" disabled"#, .html, state: .rawString)
        #expect(middle.tokens == ["property:type", #"string:"text""#, "property:disabled"] && middle.end == .rawString)
        let last = lex("/>", .html, state: .rawString)
        #expect(last.tokens.isEmpty && last.end == .normal)
    }
}
