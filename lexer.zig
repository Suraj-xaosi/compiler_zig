const std = @import("std");

// Token ke types
const TokenKind = enum {
    number,
    plus,
    minus,
    star,
    slash,
    lparen,
    rparen,
    eof,
    invalid,
};

// Ek token = kind + uska text + line number
const Token = struct {
    kind: TokenKind,
    text: []const u8,
    line: usize,
};

const Lexer = struct {
    source: []const u8,
    pos: usize = 0,
    line: usize = 1,

    fn init(source: []const u8) Lexer {
        return .{ .source = source };
    }

    fn skipWhitespace(self: *Lexer) void {
        while (self.pos < self.source.len) {
            const c = self.source[self.pos];
            if (c == '\n') {
                self.line += 1;
                self.pos += 1;
            } else if (c == ' ' or c == '\t' or c == '\r') {
                self.pos += 1;
            } else {
                break;
            }
        }
    }

    fn make(self: *Lexer, kind: TokenKind, start: usize) Token {
        return .{ .kind = kind, .text = self.source[start..self.pos], .line = self.line };
    }

    fn next(self: *Lexer) Token {
        self.skipWhitespace();

        if (self.pos >= self.source.len) {
            return .{ .kind = .eof, .text = "", .line = self.line };
        }

        const start = self.pos;
        const c = self.source[self.pos];
        self.pos += 1;

        // Number: digits padhte raho jab tak digits mil rahe hain
        if (std.ascii.isDigit(c)) {
            while (self.pos < self.source.len and std.ascii.isDigit(self.source[self.pos])) {
                self.pos += 1;
            }
            return self.make(.number, start);
        }

        // Single-character tokens
        const kind: TokenKind = switch (c) {
            '+' => .plus,
            '-' => .minus,
            '*' => .star,
            '/' => .slash,
            '(' => .lparen,
            ')' => .rparen,
            else => .invalid,
        };
        return self.make(kind, start);
    }
};

pub fn main() void {
    var lexer = Lexer.init("1 + 2 * (3 - 4)");
    while (true) {
        const tok = lexer.next();
        std.debug.print("{s} '{s}'\n", .{ @tagName(tok.kind), tok.text });
        if (tok.kind == .eof) break;
    }
}
