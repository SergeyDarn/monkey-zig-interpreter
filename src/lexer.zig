const std = @import("std");
const token = @import("token.zig");

const Token = token.Token;
const TokenType = token.TokenType;

pub const Lexer = struct {
    input: []const u8,
    position: u32,
    allocator: std.mem.Allocator,

    fn curChar(self: Lexer) u8 {
        return self.input[self.position];
    }

    fn nextChar(self: Lexer) u8 {
        return self.input[self.position + 1];
    }

    fn isEndOfFile(self: Lexer) bool {
        return self.position >= self.input.len;
    }

    fn isLastChar(self: Lexer) bool {
        return self.position + 1 >= self.input.len;
    }

    fn next(self: *Lexer) void {
        self.position += 1;
    }

    fn eatWhitespace(self: *Lexer) void {
        while (!self.isEndOfFile() and TokenType.isWhitespace(self.curChar())) {
            self.position += 1;
        }
    }

    fn readStr(self: *Lexer) !Token {
        var reading_str = try std.ArrayList(u8).initCapacity(self.allocator, 0);
        defer reading_str.deinit(self.allocator);

        try reading_str.append(self.allocator, self.curChar());

        while (!TokenType.isWhitespace(self.nextChar()) and !TokenType.isCharToken(self.nextChar())) {
            try reading_str.append(self.allocator, self.nextChar());
            self.next();
        }

        const token_type = TokenType.fromString(reading_str.items, false);

        return try Token.new(token_type.?, reading_str.items, self.allocator);
    }

    fn readChar(self: *Lexer) ?TokenType {
        const token_type = TokenType.fromChar(self.curChar());
        if (token_type) |value| {
            if (!TokenType.isAmbiguousChar(self.curChar()) or self.isLastChar()) {
                return value;
            }
        }

        const token_type_two_char = TokenType.fromString(&[2]u8{ self.curChar(), self.nextChar() }, true);
        if (token_type_two_char) |value| {
            self.next();
            return value;
        }

        return token_type;
    }

    pub fn new(input: []const u8, allocator: std.mem.Allocator) !Lexer {
        return .{
            .input = input,
            .position = 0,
            .allocator = allocator,
        };
    }

    pub fn nextToken(self: *Lexer) !Token {
        self.eatWhitespace();

        if (self.isEndOfFile()) {
            return try Token.new(TokenType.EndOfFile, TokenType.EndOfFile.toString(), self.allocator);
        }

        defer self.next();

        const token_type = self.readChar();
        if (token_type) |value| {
            return try Token.new(value, value.toString(), self.allocator);
        }

        return self.readStr();
    }
};
