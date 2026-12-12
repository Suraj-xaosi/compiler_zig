//
//E->E+T
//E->E+T
//E->T
//
//
//T->T*F
//T->T/F
//T->F
//
//
//F->INTERGER
//F->(E)
//
const std = @import("std");

const TokenType = enum {
    NUMBER,
    PLUS,
    MINUS,
    STAR,
    SLASH,
    LPAREN,
    RPAREN,
};

const Token = struct {
    Type: TokenType,
    Literal: []const u8,
    LineNumber: usize,
};

const Lexer = struct {
    input: []const u8, // program that will come from outside as input
    tokens: std.ArrayList(Token) = .empty, //will be storing tokens here to give parsser
    current_pos: usize = 0, //position pointer for charector on program slice/string
    line: usize = 1, //line pointer

    fn init(input: []const u8) Lexer { //initialse of lexer
        return .{ .input = input };
    }

    fn deinit(self: *Lexer, allocator: std.mem.Allocator) void { //ok so this will clear tokens from heap memory after lexer life ends ONLY IF DENIT IS USED.
        self.tokens.deinit(allocator); //calling deinit of tokens which is provided by std.arraylist because it takes memory in heap .
    }

    fn ScanTokens(self: *Lexer, allocator: std.mem.Allocator) ![]const Token { // it will retrun list of tokens

    }
};
