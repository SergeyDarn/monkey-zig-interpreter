const std = @import("std");
const token = @import("token.zig");

const LexerError = error{EndOfFile};
const Token = token.Token;
const TokenType = token.TokenType;

pub const Lexer = struct {
    input: []const u8,
    position: u32,
    token_str: std.ArrayList(u8),
    allocator: std.mem.Allocator,

    fn currentChar(self: Lexer) u8 {
        return self.input[self.position];
    }

    fn tokenStr(self: Lexer) []const u8 {
        return self.token_str.items;
    }

    fn resetTokenStr(self: *Lexer) void {
        self.token_str.clearAndFree(self.allocator);
    }

    fn appendTokenStr(self: *Lexer, char: u8) !void {
        try self.token_str.append(self.allocator, char);
    }

    fn isEndOfFile(self: Lexer) bool {
        return self.position >= self.input.len;
    }

    fn isEndOfFileSafe(self: Lexer) bool {
        return self.position + 1 >= self.input.len;
    }

    fn skipWhitespace(self: *Lexer) void {
        while (!self.isEndOfFileSafe() and TokenType.isWhitespace(self.currentChar())) {
            self.position += 1;
        }
    }

    fn buildTokenStr(self: *Lexer) !void {
        std.debug.print("Build tokenStr(): {s}\n", .{self.tokenStr()});
        if (self.isEndOfFileSafe()) {
            self.position += 1;
            return;
        }

        const next_char = self.input[self.position + 1];
        std.debug.print("next_char {s}\n", .{&[1]u8{next_char}});
        if (TokenType.isWhitespace(next_char)) {
            std.debug.print("WHITESPACE\n", .{});
            self.position += 2;
            return;
        }

        if (self.tokenStr().len == 1 and TokenType.isAmbiguousChar(self.currentChar())) {
            try self.appendTokenStr(next_char);

            if (TokenType.isToken(self.tokenStr())) {
                self.position += 2;
                return;
            } else {
                _ = self.token_str.pop();
            }
        }

        self.position += 1;

        if (TokenType.isToken(self.tokenStr()) or TokenType.isToken(&[1]u8{next_char})) {
            return;
        }

        try self.appendTokenStr(next_char);
        try self.buildTokenStr();
    }

    fn readTokenStr(self: *Lexer) !void {
        std.debug.print("\n", .{});
        self.skipWhitespace();

        if (self.isEndOfFile()) {
            return LexerError.EndOfFile;
        }

        self.resetTokenStr();
        try self.appendTokenStr(self.currentChar());
        try self.buildTokenStr();
    }

    fn buildToken(self: *Lexer) !Token {
        self.readTokenStr() catch |err| switch (err) {
            LexerError.EndOfFile => return Token.new(TokenType.EndOfFile, ""),
            else => return err,
        };

        const str = self.token_str.items;
        const token_type = TokenType.fromString(str, false) orelse TokenType.Illegal;
        const token_value = switch (token_type) {
            .Identifier => str,
            .Int => str,
            .Bool => str,
            else => "",
        };
        std.debug.print("TOKEN TYPE: {s}\n", .{token_type.toString()});
        std.debug.print("TOKEN VALUE: {s}\n", .{token_value});

        return Token.new(token_type, token_value);
    }

    pub fn new(input: []const u8, allocator: std.mem.Allocator) !Lexer {
        const char_list = try std.ArrayList(u8).initCapacity(allocator, 0);
        return Lexer{
            .input = input,
            .position = 0,
            .allocator = allocator,
            .token_str = char_list,
        };
    }

    pub fn deinit(self: *Lexer) void {
        self.token_str.deinit(self.allocator);
    }

    pub fn readToken(self: *Lexer) !Token {
        return try self.buildToken();
    }
};

fn testLexer(input: []const u8, want: std.ArrayList(Token)) !void {
    var lexer = try Lexer.new(input, std.testing.allocator);
    defer lexer.deinit();

    for (want.items) |wantItem| {
        const got = try lexer.readToken();
        try std.testing.expectEqualSlices(u8, wantItem.type.toString(), got.type.toString());
        try std.testing.expectEqualSlices(u8, wantItem.literal, got.literal);
    }
}

test "one character tokens" {
    const input = "!+-/%=(){},;<>";
    var want = try std.ArrayList(Token).initCapacity(std.testing.allocator, 0);
    defer want.deinit(std.testing.allocator);

    try want.appendSlice(std.testing.allocator, &[_]Token{
        Token.new(TokenType.Not, ""),
        Token.new(TokenType.Plus, ""),
        Token.new(TokenType.Minus, ""),
        Token.new(TokenType.Divide, ""),
        Token.new(TokenType.Remainder, ""),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.OpenParentheses, ""),
        Token.new(TokenType.CloseParentheses, ""),
        Token.new(TokenType.OpenBracket, ""),
        Token.new(TokenType.CloseBracket, ""),
        Token.new(TokenType.Comma, ""),
        Token.new(TokenType.Semicolon, ""),
        Token.new(TokenType.LessThan, ""),
        Token.new(TokenType.GreaterThan, ""),
        Token.new(TokenType.EndOfFile, ""),
    });

    try testLexer(input, want);
}

test "most basic tokens" {
    const input =
        \\ let five = 5;
        \\ let ten = 10;
        \\ let add = fn(x, y) {
        \\     x + y;
        \\ };
        \\ let result = add(five, ten);
    ;
    var want = try std.ArrayList(Token).initCapacity(std.testing.allocator, 0);
    defer want.deinit(std.testing.allocator);

    try want.appendSlice(std.testing.allocator, &[_]Token{
        Token.new(TokenType.Let, ""),
        Token.new(TokenType.Identifier, "five"),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.Int, "5"),
        Token.new(TokenType.Semicolon, ""),

        Token.new(TokenType.Let, ""),
        Token.new(TokenType.Identifier, "ten"),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.Int, "10"),
        Token.new(TokenType.Semicolon, ""),

        Token.new(TokenType.Let, ""),
        Token.new(TokenType.Identifier, "add"),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.Function, ""),
        Token.new(TokenType.OpenParentheses, ""),
        Token.new(TokenType.Identifier, "x"),
        Token.new(TokenType.Comma, ""),
        Token.new(TokenType.Identifier, "y"),
        Token.new(TokenType.CloseParentheses, ""),
        Token.new(TokenType.OpenBracket, ""),

        Token.new(TokenType.Identifier, "x"),
        Token.new(TokenType.Plus, ""),
        Token.new(TokenType.Identifier, "y"),
        Token.new(TokenType.Semicolon, ""),
        Token.new(TokenType.CloseBracket, ""),
        Token.new(TokenType.Semicolon, ""),

        Token.new(TokenType.Let, ""),
        Token.new(TokenType.Identifier, "result"),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.Identifier, "add"),
        Token.new(TokenType.OpenParentheses, ""),
        Token.new(TokenType.Identifier, "five"),
        Token.new(TokenType.Comma, ""),
        Token.new(TokenType.Identifier, "ten"),
        Token.new(TokenType.CloseParentheses, ""),
        Token.new(TokenType.Semicolon, ""),

        Token.new(TokenType.EndOfFile, ""),
    });

    try testLexer(input, want);
}

test "bool tokens" {
    const input =
        \\ let is_admin = false;
        \\ let is_user = true;
    ;
    var want = try std.ArrayList(Token).initCapacity(std.testing.allocator, 0);
    defer want.deinit(std.testing.allocator);

    try want.appendSlice(std.testing.allocator, &[_]Token{
        Token.new(TokenType.Let, ""),
        Token.new(TokenType.Identifier, "is_admin"),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.Bool, "false"),
        Token.new(TokenType.Semicolon, ""),

        Token.new(TokenType.Let, ""),
        Token.new(TokenType.Identifier, "is_user"),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.Bool, "true"),
        Token.new(TokenType.Semicolon, ""),
    });

    try testLexer(input, want);
}

test "simple math operators" {
    const input = "+=-/*%<>";
    var want = try std.ArrayList(Token).initCapacity(std.testing.allocator, 0);
    defer want.deinit(std.testing.allocator);

    try want.appendSlice(std.testing.allocator, &[_]Token{
        Token.new(TokenType.Plus, ""),
        Token.new(TokenType.Assign, ""),
        Token.new(TokenType.Minus, ""),
        Token.new(TokenType.Divide, ""),
        Token.new(TokenType.Multiply, ""),
        Token.new(TokenType.Remainder, ""),
        Token.new(TokenType.LessThan, ""),
        Token.new(TokenType.GreaterThan, ""),
    });

    try testLexer(input, want);
}

test "if else function tokens" {
    const input =
        \\ fn avenger(is_cool) {
        \\     if (is_cool) {
        \\         return 1;
        \\     } else {
        \\         return 0;
        \\     }
        \\ }
    ;
    var want = try std.ArrayList(Token).initCapacity(std.testing.allocator, 0);
    defer want.deinit(std.testing.allocator);

    try want.appendSlice(std.testing.allocator, &[_]Token{
        Token.new(TokenType.Function, ""),
        Token.new(TokenType.Identifier, "avenger"),
        Token.new(TokenType.OpenParentheses, ""),
        Token.new(TokenType.Identifier, "is_cool"),
        Token.new(TokenType.CloseParentheses, ""),
        Token.new(TokenType.OpenBracket, ""),

        Token.new(TokenType.If, ""),
        Token.new(TokenType.OpenParentheses, ""),
        Token.new(TokenType.Identifier, "is_cool"),
        Token.new(TokenType.CloseParentheses, ""),
        Token.new(TokenType.OpenBracket, ""),

        Token.new(TokenType.Return, ""),
        Token.new(TokenType.Int, "1"),
        Token.new(TokenType.Semicolon, ""),

        Token.new(TokenType.CloseBracket, ""),
        Token.new(TokenType.Else, ""),
        Token.new(TokenType.OpenBracket, ""),

        Token.new(TokenType.Return, ""),
        Token.new(TokenType.Int, "0"),
        Token.new(TokenType.Semicolon, ""),

        Token.new(TokenType.CloseBracket, ""),

        Token.new(TokenType.CloseBracket, ""),
        Token.new(TokenType.EndOfFile, ""),
    });

    try testLexer(input, want);
}

test "two character tokens" {
    const input =
        \\ == =
        \\ <<=<
        \\ !!=!
        \\ >>=>
        \\
        \\
    ;
    var want = try std.ArrayList(Token).initCapacity(std.testing.allocator, 0);
    defer want.deinit(std.testing.allocator);

    try want.appendSlice(std.testing.allocator, &[_]Token{
        Token.new(TokenType.Equals, ""),
        Token.new(TokenType.Assign, ""),

        Token.new(TokenType.LessThan, ""),
        Token.new(TokenType.LessThanOrEquals, ""),
        Token.new(TokenType.LessThan, ""),

        Token.new(TokenType.Not, ""),
        Token.new(TokenType.NotEquals, ""),
        Token.new(TokenType.Not, ""),

        Token.new(TokenType.GreaterThan, ""),
        Token.new(TokenType.GreaterThanOrEquals, ""),
        Token.new(TokenType.GreaterThan, ""),
    });

    try testLexer(input, want);
}
