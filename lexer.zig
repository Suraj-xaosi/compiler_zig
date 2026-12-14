//
//E->E+T
//E->E-T
//E->T
//
//T->T*F
//T->T/F
//T->F
//
//F->INTEGER
//F->(E)
//
const std = @import("std");

pub const TokenType = enum {
    NUMBER,
    PLUS,
    MINUS,
    STAR,
    SLASH,
    LPAREN,
    RPAREN,
    EOF,
};

pub const Token = struct {
    Type: TokenType,
    Literal: []const u8,
    LineNumber: usize,
};

pub const Lexer = struct {
    input: []const u8,
    tokens: std.ArrayList(Token) = .empty,
    currentPos: usize = 0,
    line: usize = 1,

    pub fn init(input: []const u8) Lexer {
        return .{ .input = input };
    }

    pub fn deinit(self: *Lexer, allocator: std.mem.Allocator) void {
        self.tokens.deinit(allocator);
    }

    pub fn scanTokens(self: *Lexer, allocator: std.mem.Allocator) !std.ArrayList(Token) {
        while (self.currentPos < self.input.len) {
            const c = self.input[self.currentPos];

            switch (c) {
                ' ', '\t', '\r' => self.currentPos += 1,
                '\n' => {
                    self.currentPos += 1;
                    self.line += 1;
                },

                '+' => try self.addToken(allocator, .PLUS, 1),
                '-' => try self.addToken(allocator, .MINUS, 1),
                '*' => try self.addToken(allocator, .STAR, 1),
                '/' => try self.addToken(allocator, .SLASH, 1),
                '(' => try self.addToken(allocator, .LPAREN, 1),
                ')' => try self.addToken(allocator, .RPAREN, 1),

                '0'...'9' => {
                    const length = self.scanNumber();
                    try self.addToken(allocator, .NUMBER, length);
                },

                else => return error.UnexpectedCharacter,
            }
        }

        // Yahan 'try' lagana zaroori tha
        try self.tokens.append(
            allocator,
            .{
                .Type = TokenType.EOF,
                .Literal = "",
                .LineNumber = self.line,
            },
        );

        return self.tokens;
    }

    fn addToken(self: *Lexer, allocator: std.mem.Allocator, t: TokenType, len: usize) !void {
        const start = self.currentPos;
        self.currentPos += len;
        try self.tokens.append(
            allocator,
            .{
                .Type = t,
                .Literal = self.input[start..self.currentPos],
                .LineNumber = self.line,
            },
        );
    }

    fn scanNumber(self: *Lexer) usize {
        var end = self.currentPos;
        while (end < self.input.len and std.ascii.isDigit(self.input[end])) {
            end += 1;
        }
        return end - self.currentPos;
    }
};
