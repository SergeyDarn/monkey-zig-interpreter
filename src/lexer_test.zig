const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");

const Token = token.Token;
const TokenType = token.TokenType;

fn testLexer(input: []const u8, want: []Token) !void {
    var l = try lexer.Lexer.new(input, std.testing.allocator);

    for (want) |want_token| {
        const got_token = try l.nextToken();
        defer got_token.deinit();

        try std.testing.expectEqualSlices(u8, want_token.type.toString(), got_token.type.toString());
        try std.testing.expectEqualSlices(u8, want_token.literal, got_token.literal);
    }

    token.deinitTokens(want);
}

fn newToken(token_type: TokenType, literal: []const u8) Token {
    return Token.new(token_type, literal, std.testing.allocator) catch |err| {
        @panic(@errorName(err));
    };
}

test "one character tokens" {
    const input = "!+-/%=(){},;<>";
    var want = [_]Token{
        newToken(TokenType.Not, "!"),
        newToken(TokenType.Plus, "+"),
        newToken(TokenType.Minus, "-"),
        newToken(TokenType.Divide, "/"),
        newToken(TokenType.Remainder, "%"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.OpenParentheses, "("),
        newToken(TokenType.CloseParentheses, ")"),
        newToken(TokenType.OpenBracket, "{"),
        newToken(TokenType.CloseBracket, "}"),
        newToken(TokenType.Comma, ","),
        newToken(TokenType.Semicolon, ";"),
        newToken(TokenType.LessThan, "<"),
        newToken(TokenType.GreaterThan, ">"),
        newToken(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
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
    var want = [_]Token{
        newToken(TokenType.Let, "let"),
        newToken(TokenType.Identifier, "five"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.Int, "5"),
        newToken(TokenType.Semicolon, ";"),

        newToken(TokenType.Let, "let"),
        newToken(TokenType.Identifier, "ten"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.Int, "10"),
        newToken(TokenType.Semicolon, ";"),

        newToken(TokenType.Let, "let"),
        newToken(TokenType.Identifier, "add"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.Function, "fn"),
        newToken(TokenType.OpenParentheses, "("),
        newToken(TokenType.Identifier, "x"),
        newToken(TokenType.Comma, ","),
        newToken(TokenType.Identifier, "y"),
        newToken(TokenType.CloseParentheses, ")"),
        newToken(TokenType.OpenBracket, "{"),

        newToken(TokenType.Identifier, "x"),
        newToken(TokenType.Plus, "+"),
        newToken(TokenType.Identifier, "y"),
        newToken(TokenType.Semicolon, ";"),
        newToken(TokenType.CloseBracket, "}"),
        newToken(TokenType.Semicolon, ";"),

        newToken(TokenType.Let, "let"),
        newToken(TokenType.Identifier, "result"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.Identifier, "add"),
        newToken(TokenType.OpenParentheses, "("),
        newToken(TokenType.Identifier, "five"),
        newToken(TokenType.Comma, ","),
        newToken(TokenType.Identifier, "ten"),
        newToken(TokenType.CloseParentheses, ")"),
        newToken(TokenType.Semicolon, ";"),

        newToken(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
}

test "bool tokens" {
    const input =
        \\ let is_admin = false;
        \\ let is_user = true;
    ;
    var want = [_]Token{
        newToken(TokenType.Let, "let"),
        newToken(TokenType.Identifier, "is_admin"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.Bool, "false"),
        newToken(TokenType.Semicolon, ";"),

        newToken(TokenType.Let, "let"),
        newToken(TokenType.Identifier, "is_user"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.Bool, "true"),
        newToken(TokenType.Semicolon, ";"),
        newToken(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
}

test "simple math operators" {
    const input = "+=-/*%<>";
    var want = [_]Token{
        newToken(TokenType.Plus, "+"),
        newToken(TokenType.Assign, "="),
        newToken(TokenType.Minus, "-"),
        newToken(TokenType.Divide, "/"),
        newToken(TokenType.Multiply, "*"),
        newToken(TokenType.Remainder, "%"),
        newToken(TokenType.LessThan, "<"),
        newToken(TokenType.GreaterThan, ">"),
        newToken(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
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
    var want = [_]Token{
        newToken(TokenType.Function, "fn"),
        newToken(TokenType.Identifier, "avenger"),
        newToken(TokenType.OpenParentheses, "("),
        newToken(TokenType.Identifier, "is_cool"),
        newToken(TokenType.CloseParentheses, ")"),
        newToken(TokenType.OpenBracket, "{"),

        newToken(TokenType.If, "if"),
        newToken(TokenType.OpenParentheses, "("),
        newToken(TokenType.Identifier, "is_cool"),
        newToken(TokenType.CloseParentheses, ")"),
        newToken(TokenType.OpenBracket, "{"),

        newToken(TokenType.Return, "return"),
        newToken(TokenType.Int, "1"),
        newToken(TokenType.Semicolon, ";"),

        newToken(TokenType.CloseBracket, "}"),
        newToken(TokenType.Else, "else"),
        newToken(TokenType.OpenBracket, "{"),

        newToken(TokenType.Return, "return"),
        newToken(TokenType.Int, "0"),
        newToken(TokenType.Semicolon, ";"),

        newToken(TokenType.CloseBracket, "}"),

        newToken(TokenType.CloseBracket, "}"),
        newToken(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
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
    var want = [_]Token{
        newToken(TokenType.Equals, "=="),
        newToken(TokenType.Assign, "="),

        newToken(TokenType.LessThan, "<"),
        newToken(TokenType.LessThanOrEquals, "<="),
        newToken(TokenType.LessThan, "<"),

        newToken(TokenType.Not, "!"),
        newToken(TokenType.NotEquals, "!="),
        newToken(TokenType.Not, "!"),

        newToken(TokenType.GreaterThan, ">"),
        newToken(TokenType.GreaterThanOrEquals, ">="),
        newToken(TokenType.GreaterThan, ">"),
        newToken(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
}
