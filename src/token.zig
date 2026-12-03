const std = @import("std");

var single_char_types = [_]TokenType{
    .Not,
    .Assign,
    .Plus,
    .Minus,
    .Multiply,
    .Divide,
    .LessThan,
    .GreaterThan,
    .Remainder,
    .Comma,
    .Semicolon,

    .OpenParentheses,
    .CloseParentheses,
    .OpenBracket,
    .CloseBracket,
};

var multi_char_types = [_]TokenType{
    .Equals,
    .NotEquals,
    .LessThanOrEquals,
    .GreaterThanOrEquals,

    .Function,
    .Let,
    .If,
    .Else,
    .Return,
};

pub const TokenType = enum {
    Function,
    Let,
    If,
    Else,
    Return,

    Assign,
    Plus,
    Minus,
    Multiply,
    Divide,
    LessThan,
    GreaterThan,
    Remainder,
    Comma,
    Semicolon,
    Not,

    Equals,
    NotEquals,
    LessThanOrEquals,
    GreaterThanOrEquals,

    OpenParentheses,
    CloseParentheses,
    OpenBracket,
    CloseBracket,

    Int,
    Bool,
    Identifier,
    Illegal,
    EndOfFile,

    pub fn toString(self: TokenType) []const u8 {
        return switch (self) {
            .Function => "fn",
            .Let => "let",
            .Int => "int",
            .Bool => "bool",
            .If => "if",
            .Else => "else",
            .Return => "return",

            .Not => "!",
            .Assign => "=",
            .Plus => "+",
            .Minus => "-",
            .Divide => "/",
            .LessThan => "<",
            .GreaterThan => ">",
            .Remainder => "%",
            .Multiply => "*",
            .Comma => ",",
            .Semicolon => ";",

            .Equals => "==",
            .NotEquals => "!=",
            .LessThanOrEquals => "<=",
            .GreaterThanOrEquals => ">=",

            .OpenParentheses => "(",
            .CloseParentheses => ")",
            .OpenBracket => "{",
            .CloseBracket => "}",

            .Identifier => "IDENTIFIER",
            .Illegal => "ILLEGAL",
            .EndOfFile => "EOF",
        };
    }

    pub fn isAmbiguousChar(char: u8) bool {
        return switch (char) {
            '=', '!', '<', '>' => true,
            else => false,
        };
    }

    pub fn match(token_types: []TokenType, str: []const u8) ?TokenType {
        for (token_types) |token_type| {
            if (TokenType.isEqual(str, token_type)) {
                return token_type;
            }
        }

        return null;
    }

    pub fn isEqual(str: []const u8, tokenType: TokenType) bool {
        return std.mem.eql(u8, str, tokenType.toString());
    }

    pub fn isBool(str: []const u8) bool {
        return std.mem.eql(u8, str, "true") or std.mem.eql(u8, str, "false");
    }

    pub fn isInt(str: []const u8) bool {
        return str[0] >= '0' and str[0] <= '9';
    }

    pub fn isWhitespace(char: u8) bool {
        return char == ' ' or char == '\n' or char == '\t' or char == '\r';
    }

    pub fn isCharToken(char: u8) bool {
        return fromChar(char) != null;
    }

    pub fn fromChar(char: u8) ?TokenType {
        return TokenType.match(&single_char_types, &[1]u8{char});
    }

    pub fn fromString(str: []const u8, exact: bool) ?TokenType {
        const token_type = TokenType.match(&multi_char_types, str);
        if (token_type) |value| {
            return value;
        }

        if (exact) {
            return null;
        }

        if (isBool(str)) {
            return .Bool;
        }

        if (isInt(str)) {
            return .Int;
        }

        return .Identifier;
    }
};

pub fn deinitTokens(tokens: []Token) void {
    for (tokens) |token| {
        // std.debug.print("🪚 type: {}\n", .{token.type});
        // std.debug.print("🪚 literal: {s}\n", .{token.literal});
        token.deinit();
    }
}

pub const Token = struct {
    type: TokenType,
    literal: []const u8,
    allocator: std.mem.Allocator,

    pub fn new(
        token_type: TokenType,
        literal: []const u8,
        allocator: std.mem.Allocator,
    ) !Token {
        const literal_copy = try allocator.dupe(u8, literal);

        return .{
            .type = token_type,
            .literal = literal_copy,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: Token) void {
        self.allocator.free(self.literal);
    }
};
