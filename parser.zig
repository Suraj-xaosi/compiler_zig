//E->E+T
//E->E-T
//E->T

//T->T*F
//T->T/F
//T->F

//F->INTERGER
//F->(E)

const std = @import("std");
const lexer = @import("lexer.zig");

pub const Node = union(enum) {
    Number: usize,
    Binary: struct { op: lexer.TokenType, left: *const Node, right: *const Node },
};

pub const Parser = struct {
    tokens: []const lexer.Token,
    pos: usize = 0,
    allocator: std.mem.Allocator,

    pub const ParseError = error{
        UnexpectedToken,
        ExpectedRightParen,
        OutOfMemory,
        InvalidCharacter,
        Overflow,
    };

    pub fn init(tokens: []const lexer.Token, allocator: std.mem.Allocator) Parser {
        return .{ .allocator = allocator, .tokens = tokens };
    }

    pub fn parse(self: *Parser) ParseError!*const Node {
        const root = try self.parseE();
        if (self.peek().Type != .EOF) {
            return ParseError.UnexpectedToken;
        }
        return root;
    }

    fn peek(self: *Parser) lexer.Token {
        return self.tokens[self.pos];
    }

    fn advance(self: *Parser) lexer.Token {
        const token = self.peek();
        if (token.Type != .EOF) {
            self.pos += 1;
        }
        return token;
    }

    fn makeNode(self: *Parser, data: Node) ParseError!*const Node {
        const node = try self.allocator.create(Node);
        node.* = data;
        return node;
    }

    fn parseE(self: *Parser) ParseError!*const Node {
        var left = try self.parseT();

        while (self.peek().Type == .PLUS or self.peek().Type == .MINUS) {
            const op = self.advance();
            const right = try self.parseT();

            left = try self.makeNode(.{ .Binary = .{
                .op = op.Type,
                .left = left,
                .right = right,
            } });
        }
        return left;
    }

    fn parseT(self: *Parser) ParseError!*const Node {
        var left = try self.parseF();

        while (self.peek().Type == .STAR or self.peek().Type == .SLASH) {
            const op = self.advance();
            const right = try self.parseF();

            left = try self.makeNode(.{ .Binary = .{
                .op = op.Type,
                .left = left,
                .right = right,
            } });
        }
        return left;
    }

    fn parseF(self: *Parser) ParseError!*const Node {
        const tok = self.advance();

        if (tok.Type == .NUMBER) {
            const lit = try std.fmt.parseInt(usize, tok.Literal, 10);
            return self.makeNode(.{ .Number = lit });
        }

        if (tok.Type == .LPAREN) {
            const node = try self.parseE();
            if (self.advance().Type != .RPAREN) {
                return ParseError.ExpectedRightParen;
            }
            return node;
        }

        return ParseError.UnexpectedToken;
    }
};

//Poora trace. Input (5+7*3-1/1)
// Tokens ke index. 0 ( 1 5 2 + 3 7 4 * 5 3 6 - 7 1 8 / 9 1 10 ) 11 EOF
//
// parse bulata hai parseE. parseE bulata hai parseT. parseT bulata hai parseF.
// parseF index 0 ka LPAREN leta hai. pos ek ho jaati hai.
// parseF parseE bulata hai. parseE parseT bulata hai. parseT parseF bulata hai.
// parseF index 1 ka 5 leta hai. pos do. Number paanch banta hai.
// parseT dekhta hai PLUS hai. loop nahi chalta. paanch wapas.
// parseE dekhta hai PLUS hai. loop chalta hai. PLUS lete hain. pos teen.
// parseE parseT bulata hai. parseT parseF se saat leta hai. pos chaar.
// parseT dekhta hai STAR hai. loop chalta hai. STAR lete hain. pos paanch.
// parseF teen deta hai. pos chhe. parseT saat star teen ka Binary banata hai.
// parseT dekhta hai MINUS hai. loop khatam. saat star teen wapas.
// parseE paanch plus saat star teen ka Binary banata hai. yeh naya left hai.
// parseE dekhta hai MINUS hai. loop chalta hai. MINUS lete hain. pos saat.
// parseE parseT bulata hai. parseT parseF se ek leta hai. pos aath.
// parseT dekhta hai SLASH hai. loop chalta hai. SLASH lete hain. pos nau.
// parseF ek deta hai. pos das. parseT ek slash ek ka Binary banata hai.
// parseT dekhta hai RPAREN hai. loop khatam. ek slash ek wapas.
// parseE ab left minus ek slash ek ka Binary banata hai.
// parseE dekhta hai RPAREN hai. loop khatam. tree wapas parseF ko.
// parseF advance se index das ka RPAREN leta hai. jaanch sahi. pos gyarah.
// parseF tree wapas deta hai parseT ko. parseT dekhta hai EOF hai. wapas.
// parseE dekhta hai EOF hai. wapas. parse dekhta hai EOF hai. root wapas.
//
// Aakhri tree.
// ((5 + (7 * 3)) - (1 / 1))
