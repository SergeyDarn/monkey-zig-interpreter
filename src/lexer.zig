const std = @import("std");
const token = @import("token.zig");

const Token = token.Token;
const TokenType = token.TokenType;

pub const Lexer = struct {
    input: []const u8,
    position: u32,
    allocator: std.mem.Allocator,

    fn currentChar(self: Lexer) u8 {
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
        while (!self.isLastChar() and TokenType.isWhitespace(self.currentChar())) {
            self.position += 1;
        }
    }

    fn readStr(self: *Lexer) !Token {
        var reading_str = try std.ArrayList(u8).initCapacity(self.allocator, 0);
        defer reading_str.deinit(self.allocator);

        try reading_str.append(self.allocator, self.currentChar());

        // TODO: figure out if it's needed
        // if (self.isLastChar()) {
        //     self.position += 1;
        //     return;
        // }

        while (!TokenType.isWhitespace(self.nextChar()) and !TokenType.isCharToken(self.nextChar())) {
            try reading_str.append(self.allocator, self.nextChar());
            self.next();
        }

        std.debug.print("\nreadStr str {%s}\n", .{&reading_str.items});
        const token_type = TokenType.fromString(reading_str.items, false);

        return try Token.new(token_type.?, reading_str.items, self.allocator);
    }

    fn readChar(self: *Lexer) ?TokenType {
        const token_type = TokenType.fromChar(self.currentChar());
        if (token_type) |t_type| {
            if (!TokenType.isAmbiguousChar(self.currentChar()) or self.isLastChar()) {
                return t_type;
            }
        }

        const token_type_for_two = TokenType.fromString(&[2]u8{ self.currentChar(), self.nextChar() }, true);
        if (token_type_for_two) |t_type| {
            self.next();
            return t_type;
        }

        return token_type;
    }

    pub fn new(input: []const u8, allocator: std.mem.Allocator) !Lexer {
        return Lexer{
            .input = input,
            .position = 0,
            .allocator = allocator,
        };
    }

    pub fn readToken(self: *Lexer) !Token {
        self.eatWhitespace();

        if (self.isEndOfFile()) {
            return try Token.new(TokenType.EndOfFile, TokenType.EndOfFile.toString(), self.allocator);
        }

        defer self.next();

        const tokenType = self.readChar();
        if (tokenType) |t_type| {
            return try Token.new(t_type, t_type.toString(), self.allocator);
        }

        return self.readStr();
    }
};

