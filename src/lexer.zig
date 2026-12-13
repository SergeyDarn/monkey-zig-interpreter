const std = @import("std");
const token = @import("token.zig");

const Token = token.Token;
const TokenType = token.TokenType;

pub const Lexer = struct {
    input: []const u8,
    position: u32,

    pub fn init(input: []const u8) Lexer {
        return .{
            .input = input,
            .position = 0,
        };
    }

    pub fn nextToken(self: *@This()) Token {
        self.eatWhitespace();

        if (self.isEOF()) {
            return Token.init(TokenType.EOF, TokenType.EOF.toString());
        }

        defer self.next();

        const token_type = self.readChar();
        if (token_type) |value| {
            return Token.init(value, value.toString());
        }

        return self.readStr();
    }

    fn readStr(self: *@This()) Token {
        const start = self.position;
        var end = self.position + 1;

        while ((end < self.input.len) and !TokenType.isWhitespace(self.input[end]) and !TokenType.isCharToken(self.input[end])) {
            end += 1;
            self.next();
        }

        const str = self.input[start..end];
        const token_type = TokenType.fromString(str, false);

        return Token.init(token_type.?, str);
    }

    fn readChar(self: *@This()) ?TokenType {
        const token_type = TokenType.fromChar(self.curChar());
        if (self.isLastChar()) {
            return token_type;
        }
        if (token_type) |value| {
            if (!TokenType.isAmbiguousChar(self.curChar())) {
                return value;
            }
        }

        // TODO:: I need to match here only ==, <=, >= and !=
        // otherwise a variable named ifhey would be counted as keyword 'if' and 'hey'
        const token_type_two_char = TokenType.fromString(&[2]u8{ self.curChar(), self.nextChar() }, true);
        if (token_type_two_char) |value| {
            self.next();
            return value;
        }

        return token_type;
    }

    fn curChar(self: @This()) u8 {
        return self.input[self.position];
    }

    fn nextChar(self: @This()) u8 {
        return self.input[self.position + 1];
    }

    fn isEOF(self: @This()) bool {
        return self.position >= self.input.len;
    }

    fn isLastChar(self: @This()) bool {
        return self.position + 1 >= self.input.len;
    }

    fn next(self: *@This()) void {
        self.position += 1;
    }

    fn eatWhitespace(self: *@This()) void {
        while (!self.isEOF() and TokenType.isWhitespace(self.curChar())) {
            self.position += 1;
        }
    }
};
