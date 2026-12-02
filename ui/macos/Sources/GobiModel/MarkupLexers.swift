// CSS and HTML, one line at a time, like the other lexers in SyntaxTokenizer.swift.

private func isNameUnit(_ unit: UInt16) -> Bool { isIdentifierPart(unit) || unit == ascii("-") }

private func isHex(_ unit: UInt16) -> Bool { isDigit(unit) || ((unit | 0x20) >= 0x61 && (unit | 0x20) <= 0x66) }

enum CSSLexer {
    static func tokenize(_ line: [UInt16], state: LexState) -> (tokens: [SyntaxToken], end: LexState) {
        var tokens: [SyntaxToken] = []
        var cursor = 0
        let count = line.count
        func add(_ start: Int, _ end: Int, _ kind: SyntaxKind) { tokens.append(SyntaxToken(start: Int32(start), length: Int32(end - start), kind: kind)) }
        func commentEnd(from: Int) -> Int? {
            var scan = from
            while scan + 1 < count {
                if line[scan] == ascii("*") && line[scan + 1] == ascii("/") { return scan + 2 }
                scan += 1
            }
            return nil
        }
        /// A name followed by `:` is a property, unless the line opens a block after it (a selector such as `a:hover {`).
        func isProperty(nameEnd: Int) -> Bool {
            var after = nameEnd
            while after < count && (line[after] == 0x20 || line[after] == 0x09) { after += 1 }
            guard after < count, line[after] == ascii(":"), !(after + 1 < count && line[after + 1] == ascii(":")) else { return false }
            return !line[(after + 1)...].contains(ascii("{"))
        }

        if state == .blockComment {
            guard let end = commentEnd(from: 0) else { return (count > 0 ? [SyntaxToken(start: 0, length: Int32(count), kind: .comment)] : [], .blockComment) }
            add(0, end, .comment)
            cursor = end
        }
        while cursor < count {
            let unit = line[cursor]
            if unit == ascii("/") && cursor + 1 < count && line[cursor + 1] == ascii("*") {
                guard let end = commentEnd(from: cursor + 2) else { add(cursor, count, .comment); return (tokens, .blockComment) }
                add(cursor, end, .comment)
                cursor = end
            } else if unit == ascii("\"") || unit == ascii("'") {
                var end = cursor + 1
                while end < count {
                    if line[end] == ascii("\\") { end += 2; continue }
                    if line[end] == unit { end += 1; break }
                    end += 1
                }
                end = min(end, count)
                add(cursor, end, .string)
                cursor = end
            } else if unit == ascii("@") {
                var end = cursor + 1
                while end < count && isNameUnit(line[end]) { end += 1 }
                if end > cursor + 1 { add(cursor, end, .keyword) }
                cursor = end
            } else if unit == ascii("!") {
                var end = cursor + 1
                while end < count && isIdentifierPart(line[end]) { end += 1 }
                if end > cursor + 1 { add(cursor, end, .keyword) }
                cursor = end
            } else if unit == ascii("#") {
                var end = cursor + 1
                while end < count && isNameUnit(line[end]) { end += 1 }
                let hex = end - cursor - 1
                let isColour = [3, 4, 6, 8].contains(hex) && line[(cursor + 1) ..< end].allSatisfy(isHex)
                if end > cursor + 1 { add(cursor, end, isColour ? .number : .constant) }
                cursor = end
            } else if unit == ascii(".") && cursor + 1 < count && isIdentifierStart(line[cursor + 1]) {
                var end = cursor + 1
                while end < count && isNameUnit(line[end]) { end += 1 }
                add(cursor, end, .typeName)
                cursor = end
            } else if isDigit(unit) || (unit == ascii(".") && cursor + 1 < count && isDigit(line[cursor + 1])) || (unit == ascii("-") && cursor + 1 < count && isDigit(line[cursor + 1])) {
                var end = cursor + 1
                while end < count && (isDigit(line[end]) || line[end] == ascii(".")) { end += 1 }
                while end < count && (isIdentifierPart(line[end]) || line[end] == ascii("%")) { end += 1 }   // the unit: px, em, %
                if end < count, line[end] == ascii("%") { end += 1 }
                add(cursor, end, .number)
                cursor = end
            } else if isIdentifierStart(unit) || (unit == ascii("-") && cursor + 1 < count && (line[cursor + 1] == ascii("-") || isIdentifierStart(line[cursor + 1]))) {
                var end = cursor + 1
                while end < count && isNameUnit(line[end]) { end += 1 }
                if isProperty(nameEnd: end) { add(cursor, end, .key) }
                cursor = end
            } else {
                cursor += 1
            }
        }
        return (tokens, .normal)
    }
}

enum HTMLLexer {
    /// `.rawString` means "inside a tag that has not been closed yet", `.blockComment` "inside a comment".
    static func tokenize(_ line: [UInt16], state: LexState) -> (tokens: [SyntaxToken], end: LexState) {
        var tokens: [SyntaxToken] = []
        var cursor = 0
        let count = line.count
        var inTag = state == .rawString
        func add(_ start: Int, _ end: Int, _ kind: SyntaxKind) { tokens.append(SyntaxToken(start: Int32(start), length: Int32(end - start), kind: kind)) }
        func commentEnd(from: Int) -> Int? {
            var scan = from
            while scan + 2 < count {
                if line[scan] == ascii("-") && line[scan + 1] == ascii("-") && line[scan + 2] == ascii(">") { return scan + 3 }
                scan += 1
            }
            return nil
        }

        if state == .blockComment {
            guard let end = commentEnd(from: 0) else { return (count > 0 ? [SyntaxToken(start: 0, length: Int32(count), kind: .comment)] : [], .blockComment) }
            add(0, end, .comment)
            cursor = end
        }
        while cursor < count {
            let unit = line[cursor]
            if inTag {
                if unit == ascii(">") { inTag = false; cursor += 1 }
                else if unit == ascii("\"") || unit == ascii("'") {
                    var end = cursor + 1
                    while end < count && line[end] != unit { end += 1 }
                    end = min(end + 1, count)
                    add(cursor, end, .string)
                    cursor = end
                } else if unit == ascii("=") {
                    cursor += 1
                    while cursor < count && (line[cursor] == 0x20 || line[cursor] == 0x09) { cursor += 1 }
                    if cursor < count, line[cursor] != ascii("\""), line[cursor] != ascii("'") {   // an unquoted value
                        while cursor < count && line[cursor] != 0x20 && line[cursor] != 0x09 && line[cursor] != ascii(">") { cursor += 1 }
                    }
                } else if unit == 0x20 || unit == 0x09 || unit == ascii("/") { cursor += 1 }
                else {
                    var end = cursor + 1
                    while end < count, ![0x20, 0x09, ascii("="), ascii(">"), ascii("/"), ascii("\""), ascii("'")].contains(line[end]) { end += 1 }
                    add(cursor, end, .property)
                    cursor = end
                }
            } else if unit == ascii("<") {
                let next = cursor + 1 < count ? line[cursor + 1] : 0
                if next == ascii("!") || next == ascii("?") {
                    if cursor + 3 < count, line[cursor + 2] == ascii("-"), line[cursor + 3] == ascii("-") {
                        guard let end = commentEnd(from: cursor + 4) else { add(cursor, count, .comment); return (tokens, .blockComment) }
                        add(cursor, end, .comment)
                        cursor = end
                    } else {
                        var end = cursor + 2
                        while end < count && line[end] != ascii(">") { end += 1 }
                        end = min(end + 1, count)
                        add(cursor, end, .keyword)
                        cursor = end
                    }
                } else {
                    var start = cursor + 1
                    if next == ascii("/") { start += 1 }
                    guard start < count, isIdentifierStart(line[start]) else { cursor += 1; continue }
                    var end = start + 1
                    while end < count && (isNameUnit(line[end]) || line[end] == ascii(":") || line[end] == ascii(".")) { end += 1 }
                    add(start, end, .keyword)
                    cursor = end
                    inTag = true
                }
            } else if unit == ascii("&") {
                var end = cursor + 1
                while end < count && (isIdentifierPart(line[end]) || line[end] == ascii("#")) { end += 1 }
                if end < count, line[end] == ascii(";"), end > cursor + 1 { add(cursor, end + 1, .constant); cursor = end + 1 } else { cursor += 1 }
            } else {
                cursor += 1
            }
        }
        return (tokens, inTag ? .rawString : .normal)
    }
}
