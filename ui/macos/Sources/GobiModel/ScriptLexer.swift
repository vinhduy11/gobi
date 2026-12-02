// One lexer for the line-oriented languages that differ only in a few rules: SQL, shell and Dockerfile.
// Same contract as the other lexers in SyntaxTokenizer.swift: UTF-16 offsets relative to the line, state carried to the next line.

struct ScriptDialect {
    var keywords: Set<String>
    var builtins: Set<String>
    var quotes: [UInt16]
    /// `#` starts a comment at the start of a word (shell, Dockerfile) instead of `--` (SQL).
    var hashComments = false
    var dashComments = false
    var blockComments = false
    /// `$NAME`, `${NAME}` and `$#` are variables.
    var variables = false
    /// `-` belongs to a word, so `docker-compose` is one word and not `docker` and `compose`.
    var dashInWords = false
    /// Keywords count only as the first word of a line (Dockerfile instructions).
    var firstWordOnly = false
    /// A doubled quote inside a string is a quote ('it''s').
    var doubledQuotes = false
    /// A backslash escapes inside a double-quoted string.
    var escapes = false
    /// `//` starts a comment (JavaScript, TypeScript).
    var slashComments = false
    /// A backtick string runs over lines until the closing backtick.
    var templateStrings = false
    /// A number takes its letters too (`0x1F`, `1e5`, `10n`), and `$` starts or continues a name.
    var scriptNames = false

    private static func words(_ list: String) -> Set<String> { Set(list.split(separator: " ").map(String.init)) }

    static let sql = ScriptDialect(
        keywords: words("select from where insert into values update set delete create alter drop table index view database schema join inner left right outer full cross on group by order having limit offset union all distinct as and or not in is like ilike between exists case when then else end primary key foreign references unique default constraint check begin commit rollback transaction with returning using asc desc truncate grant revoke if cascade add column explain analyze"),
        builtins: words("null true false int integer bigint smallint serial bigserial varchar char text boolean bool date time timestamp timestamptz numeric decimal real float double json jsonb uuid bytea count sum avg min max coalesce now"),
        quotes: [ascii("'"), ascii("\""), ascii("`")], dashComments: true, blockComments: true, doubledQuotes: true)

    static let shell = ScriptDialect(
        keywords: words("if then else elif fi for while until do done case esac in function select time"),
        builtins: words("echo cd export exit return local read set unset source alias test true false shift eval exec trap printf pwd readonly declare"),
        quotes: [ascii("'"), ascii("\"")], hashComments: true, variables: true, dashInWords: true, escapes: true)

    private static let javascriptKeywords = "break case catch class const continue debugger default delete do else export extends finally for function if import in instanceof let new of return super switch this throw try typeof var void while with yield async await static get set from as"
    private static let javascriptBuiltins = "true false null undefined NaN Infinity console document window require module exports Promise Array Object Map Set JSON Math"

    static let javascript = ScriptDialect(
        keywords: words(javascriptKeywords), builtins: words(javascriptBuiltins),
        quotes: [ascii("'"), ascii("\"")], blockComments: true, escapes: true, slashComments: true, templateStrings: true, scriptNames: true)

    static let typescript = ScriptDialect(
        keywords: words(javascriptKeywords + " interface type enum implements namespace declare abstract readonly private protected public keyof infer is asserts satisfies override"),
        builtins: words(javascriptBuiltins + " unknown never any string number boolean symbol bigint object"),
        quotes: [ascii("'"), ascii("\"")], blockComments: true, escapes: true, slashComments: true, templateStrings: true, scriptNames: true)

    static let dockerfile = ScriptDialect(
        keywords: words("from run cmd label maintainer expose env add copy entrypoint volume user workdir arg onbuild stopsignal healthcheck shell"),
        builtins: [], quotes: [ascii("'"), ascii("\"")], hashComments: true, variables: true, dashInWords: true, firstWordOnly: true, escapes: true)
}

enum ScriptLexer {
    static func tokenize(_ line: [UInt16], state: LexState, dialect: ScriptDialect) -> (tokens: [SyntaxToken], end: LexState) {
        var tokens: [SyntaxToken] = []
        var cursor = 0
        let count = line.count
        var firstWord: String?

        func add(_ start: Int, _ end: Int, _ kind: SyntaxKind) {
            tokens.append(SyntaxToken(start: Int32(start), length: Int32(end - start), kind: kind))
        }
        func blockCommentEnd(from: Int) -> Int? {
            var scan = from
            while scan + 1 < count {
                if line[scan] == ascii("*") && line[scan + 1] == ascii("/") { return scan + 2 }
                scan += 1
            }
            return nil
        }
        func quotedEnd(_ start: Int, quote: UInt16) -> Int {
            var scan = start + 1
            while scan < count {
                if dialect.escapes && quote == ascii("\"") && line[scan] == ascii("\\") { scan += 2; continue }
                if line[scan] == quote {
                    if dialect.doubledQuotes && scan + 1 < count && line[scan + 1] == quote { scan += 2; continue }
                    return scan + 1
                }
                scan += 1
            }
            return count
        }
        func onlySpaceBefore(_ index: Int) -> Bool { line[..<index].allSatisfy { $0 == 0x20 || $0 == 0x09 } }

        /// Index just past the closing backtick at or after `from`, or nil (a backslash escapes).
        func templateEnd(from: Int) -> Int? {
            var scan = from
            while scan < count {
                if line[scan] == ascii("\\") { scan += 2; continue }
                if line[scan] == ascii("`") { return scan + 1 }
                scan += 1
            }
            return nil
        }

        if state == .rawString && dialect.templateStrings {
            guard let end = templateEnd(from: 0) else { return (count > 0 ? [SyntaxToken(start: 0, length: Int32(count), kind: .string)] : [], .rawString) }
            add(0, end, .string)
            cursor = end
        }

        if state == .blockComment {
            guard let end = blockCommentEnd(from: 0) else { return (count > 0 ? [SyntaxToken(start: 0, length: Int32(count), kind: .comment)] : [], .blockComment) }
            add(0, end, .comment)
            cursor = end
        }

        while cursor < count {
            let unit = line[cursor]
            if dialect.hashComments && unit == ascii("#") && (cursor == 0 || line[cursor - 1] == 0x20 || line[cursor - 1] == 0x09) {
                add(cursor, count, .comment)
                return (tokens, .normal)
            }
            if dialect.slashComments && unit == ascii("/") && cursor + 1 < count && line[cursor + 1] == ascii("/") {
                add(cursor, count, .comment)
                return (tokens, .normal)
            }
            if dialect.templateStrings && unit == ascii("`") {
                guard let end = templateEnd(from: cursor + 1) else {
                    add(cursor, count, .string)
                    return (tokens, .rawString)
                }
                add(cursor, end, .string)
                cursor = end
                continue
            }
            if dialect.dashComments && unit == ascii("-") && cursor + 1 < count && line[cursor + 1] == ascii("-") {
                add(cursor, count, .comment)
                return (tokens, .normal)
            }
            if dialect.blockComments && unit == ascii("/") && cursor + 1 < count && line[cursor + 1] == ascii("*") {
                guard let end = blockCommentEnd(from: cursor + 2) else {
                    add(cursor, count, .comment)
                    return (tokens, .blockComment)
                }
                add(cursor, end, .comment)
                cursor = end
            } else if dialect.quotes.contains(unit) {
                let end = quotedEnd(cursor, quote: unit)
                add(cursor, end, .string)
                cursor = end
            } else if dialect.variables && unit == ascii("$") {
                var end = cursor + 1
                if end < count, line[end] == ascii("{") {
                    while end < count && line[end] != ascii("}") { end += 1 }
                    end = min(end + 1, count)
                } else if end < count, isIdentifierStart(line[end]) {
                    while end < count && isIdentifierPart(line[end]) { end += 1 }
                } else if end < count, isDigit(line[end]) || "#?!@*$-".utf16.contains(line[end]) {
                    end += 1
                }
                if end > cursor + 1 { add(cursor, end, .property) }
                cursor = end
            } else if isDigit(unit) {
                var end = cursor + 1
                while end < count && (isDigit(line[end]) || line[end] == ascii(".") || (dialect.scriptNames && isIdentifierPart(line[end]))) { end += 1 }
                add(cursor, end, .number)
                cursor = end
            } else if isIdentifierStart(unit) || (dialect.scriptNames && unit == ascii("$")) {
                var end = cursor + 1
                while end < count && (isIdentifierPart(line[end]) || (dialect.scriptNames && line[end] == ascii("$")) || (dialect.dashInWords && line[end] == ascii("-"))) { end += 1 }
                let word = String(decoding: line[cursor ..< end], as: UTF16.self).lowercased()
                let isFirst = onlySpaceBefore(cursor)
                if isFirst { firstWord = word }
                if dialect.keywords.contains(word) && (!dialect.firstWordOnly || isFirst) {
                    add(cursor, end, .keyword)
                } else if dialect.firstWordOnly && word == "as" && firstWord == "from" {
                    add(cursor, end, .keyword)
                } else if dialect.builtins.contains(word) {
                    add(cursor, end, .builtin)
                }
                cursor = end
            } else {
                cursor += 1
            }
        }
        return (tokens, .normal)
    }
}
