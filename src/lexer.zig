const std = @import("std");
const token = @import("token.zig");

const Token = token.Token;
const TokenType = token.TokenType;

pub const Lexer = struct {
    input: []const u8,
    position: u32,

    fn curChar(self: Lexer) u8 {
        return self.input[self.position];
    }

    fn nextChar(self: Lexer) u8 {
        return self.input[self.position + 1];
    }

    fn isEOF(self: Lexer) bool {
        return self.position >= self.input.len;
    }

    fn isLastChar(self: Lexer) bool {
        return self.position + 1 >= self.input.len;
    }

    fn next(self: *Lexer) void {
        self.position += 1;
    }

    fn eatWhitespace(self: *Lexer) void {
        while (!self.isEOF() and TokenType.isWhitespace(self.curChar())) {
            self.position += 1;
        }
    }

    fn readStr(self: *Lexer) !Token {
        const start = self.position;
        var end = self.position + 1;

        const nextNotEOF = end < self.input.len;
        const nextNotWhitespace = !TokenType.isWhitespace(self.input[end]);
        const nextNotToken = !TokenType.isCharToken(self.input[end]);
        while (nextNotEOF and nextNotWhitespace and nextNotToken) {
            end += 1;
            self.next();
        }

        const str = self.input[start..end];
        const token_type = TokenType.fromString(str, false);

        return Token.new(token_type.?, str);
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

    pub fn new(input: []const u8) Lexer {
        return .{
            .input = input,
            .position = 0,
        };
    }

    pub fn nextToken(self: *Lexer) !Token {
        self.eatWhitespace();

        if (self.isEOF()) {
            return Token.new(TokenType.EOF, TokenType.EOF.toString());
        }

        defer self.next();

        const token_type = self.readChar();
        if (token_type) |value| {
            return Token.new(value, value.toString());
        }

        return self.readStr();
    }
};
