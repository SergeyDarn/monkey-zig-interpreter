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
    Identifier, // for variables' names
    Illegal,
    EndOfFile,

    // Normal types are the ones that can be
    // parsed from code naturally
    pub fn normalTypes() [20]TokenType {
        return [_]TokenType{
            .Function,
            .Let,
            .If,
            .Else,
            .Return,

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
    }

    pub fn ambiguousTypes() [4]TokenType {
        return [_]TokenType{
            .Equals,
            .NotEquals,
            .LessThanOrEquals,
            .GreaterThanOrEquals,
        };
    }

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
        return char == '=' or char == '!' or char == '<' or char == '>';
    }

    pub fn getAmbiguousToken(str: []const u8) ?TokenType {
        for (TokenType.ambiguousTypes()) |tokenType| {
            if (TokenType.isEqual(str, tokenType)) {
                return tokenType;
            }
        }

        return null;
    }

    pub fn isEqual(str: []const u8, tokenType: TokenType) bool {
        return std.mem.eql(u8, str, tokenType.toString());
    }

    pub fn isToken(str: []const u8) bool {
        return TokenType.fromString(str, true) != null;
    }

    pub fn isBool(str: []const u8) bool {
        return std.mem.eql(u8, str, "true") or std.mem.eql(u8, str, "false");
    }

    pub fn isWhitespace(char: u8) bool {
        return char == ' ' or char == '\n' or char == '\t' or char == '\r';
    }

    // TODO: refactor + optimize so when searching for keywords
    // I wouldn't loop through single character tokens
    pub fn fromString(str: []const u8, strict: bool) ?TokenType {
        if (TokenType.isAmbiguousChar(str[0]) and str.len == 2) {
            return TokenType.getAmbiguousToken(str);
        }

        for (TokenType.normalTypes()) |tokenType| {
            if (TokenType.isEqual(str, tokenType)) {
                return tokenType;
            }
        }

        if (strict) {
            return null;
        }

        if (isBool(str)) {
            return .Bool;
        }

        const is_int = std.fmt.parseInt(u32, str, 10);
        if (is_int) |_| {
            return .Int;
        } else |_| {}

        return .Identifier;
    }
};

pub const Token = struct {
    type: TokenType,
    literal: []const u8,

    pub fn new(token_type: TokenType, literal: []const u8) Token {
        return Token{
            .type = token_type,
            .literal = literal,
        };
    }
};
