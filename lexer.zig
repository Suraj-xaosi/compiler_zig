//
//E->E+T
//E->E-T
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
    currentPos: usize = 0, //position pointer for charectors on program slice/string
    line: usize = 1, //line pointer

    fn init(input: []const u8) Lexer { //initialse of lexer
        return .{ .input = input };
    }

    fn deinit(self: *Lexer, allocator: std.mem.Allocator) void { //ok so this will clear tokens from heap memory after lexer life ends ONLY IF DENIT IS USED.
        self.tokens.deinit(allocator); //calling deinit of tokens which is provided by std.arraylist because it takes memory in heap .
    }

    fn scanTokens(self: *Lexer, allocator: std.mem.Allocator) !void { // it will retrun list of tokens
        while (self.currentPos < self.input.len) { // iterate until currentpos pointer not reache to inputs ends
            const c = self.input[self.currentPos]; //grab the current charector

            switch (c) { //find what the charecter was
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

                else => return error.UnexpectedCharacter, // if nothing in TokenType then return error
            }
        }
    }

    //this method will sotor the token(type,Literal,and LineNumber) in tokens which is an arraylist
    fn addToken(self: *Lexer, allocator: std.mem.Allocator, t: TokenType, len: usize) !void {
        const start = self.currentPos;
        self.currentPos += len;
        try self.tokens.append(allocator, .{ .Type = t, .Literal = self.input[start..self.currentPos], .LineNumber = self.line });
    }

    //this method will count the length of number that is appeared in program so addtoken can get token length
    fn scanNumber(self: *Lexer) usize {
        var end = self.currentPos;
        while (end < self.input.len and std.ascii.isDigit(self.input[end])) { //those charectors on pointer end should be an digit if not then loop will stop
            end += 1;
        }
        return end - self.currentPos;
    }
};
