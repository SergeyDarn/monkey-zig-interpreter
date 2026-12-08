const std = @import("std");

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
    EOF,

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

    const str_map = std.EnumMap(TokenType, []const u8).init(.{
        .Function = "fn",
        .Let = "let",
        .Int = "int",
        .Bool = "bool",
        .If = "if",
        .Else = "else",
        .Return = "return",

        .Not = "!",
        .Assign = "=",
        .Plus = "+",
        .Minus = "-",
        .Divide = "/",
        .LessThan = "<",
        .GreaterThan = ">",
        .Remainder = "%",
        .Multiply = "*",
        .Comma = ",",
        .Semicolon = ";",

        .Equals = "==",
        .NotEquals = "!=",
        .LessThanOrEquals = "<=",
        .GreaterThanOrEquals = ">=",

        .OpenParentheses = "(",
        .CloseParentheses = ")",
        .OpenBracket = "{",
        .CloseBracket = "}",

        .Identifier = "IDENTIFIER",
        .Illegal = "ILLEGAL",
        .EOF = "EOF",
    });

    pub fn toString(self: TokenType) []const u8 {
        return str_map.getAssertContains(self);
    }

    pub fn isAmbiguousChar(char: u8) bool {
        return switch (char) {
            '=', '!', '<', '>' => true,
            else => false,
        };
    }

    pub fn getMatcher(token_types: []TokenType) (fn (str: []const u8) ?TokenType) {
        return struct {
            fn match(str: []const u8) ?TokenType {
                for (token_types) |token_type| {
                    if (TokenType.isEqual(str, token_type)) {
                        return token_type;
                    }
                }

                return null;
            }
        }.match;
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
        const match = comptime (TokenType.getMatcher(&single_char_types));
        return match(&[1]u8{char});
    }

    /// If exact = true - returns only direct matches to multi_char_types
    /// (keywords and two-char comparison operators like ==)
    /// returns null if match is not found
    ///
    /// If exact = false - match is always found
    /// null return can't happen
    /// In addition to multi_char_types, function can return
    /// .Bool, .Int, .Identifier
    pub fn fromString(str: []const u8, exact: bool) ?TokenType {
        const match = comptime (TokenType.getMatcher(&multi_char_types));
        const token_type = match(str);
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

pub const Token = struct {
    type: TokenType,
    literal: []const u8,

    pub fn init(
        token_type: TokenType,
        literal: []const u8,
    ) Token {
        return .{
            .type = token_type,
            .literal = literal,
        };
    }
};
