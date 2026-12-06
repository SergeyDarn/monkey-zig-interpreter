const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");

const Token = token.Token;
const TokenType = token.TokenType;

fn testLexer(input: []const u8, want: []Token) !void {
    var l = try lexer.Lexer.new(input);

    for (want) |want_token| {
        const got_token = try l.nextToken();

        try std.testing.expectEqualSlices(u8, want_token.type.toString(), got_token.type.toString());
        try std.testing.expectEqualSlices(u8, want_token.literal, got_token.literal);
    }
}

test "one character tokens" {
    const input = "!+-/%=(){},;<>";
    var want = [_]Token{
        Token.new(TokenType.Not, "!"),
        Token.new(TokenType.Plus, "+"),
        Token.new(TokenType.Minus, "-"),
        Token.new(TokenType.Divide, "/"),
        Token.new(TokenType.Remainder, "%"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.OpenParentheses, "("),
        Token.new(TokenType.CloseParentheses, ")"),
        Token.new(TokenType.OpenBracket, "{"),
        Token.new(TokenType.CloseBracket, "}"),
        Token.new(TokenType.Comma, ","),
        Token.new(TokenType.Semicolon, ";"),
        Token.new(TokenType.LessThan, "<"),
        Token.new(TokenType.GreaterThan, ">"),
        Token.new(TokenType.EndOfFile, "EOF"),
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
        Token.new(TokenType.Let, "let"),
        Token.new(TokenType.Identifier, "five"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.Int, "5"),
        Token.new(TokenType.Semicolon, ";"),

        Token.new(TokenType.Let, "let"),
        Token.new(TokenType.Identifier, "ten"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.Int, "10"),
        Token.new(TokenType.Semicolon, ";"),

        Token.new(TokenType.Let, "let"),
        Token.new(TokenType.Identifier, "add"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.Function, "fn"),
        Token.new(TokenType.OpenParentheses, "("),
        Token.new(TokenType.Identifier, "x"),
        Token.new(TokenType.Comma, ","),
        Token.new(TokenType.Identifier, "y"),
        Token.new(TokenType.CloseParentheses, ")"),
        Token.new(TokenType.OpenBracket, "{"),

        Token.new(TokenType.Identifier, "x"),
        Token.new(TokenType.Plus, "+"),
        Token.new(TokenType.Identifier, "y"),
        Token.new(TokenType.Semicolon, ";"),
        Token.new(TokenType.CloseBracket, "}"),
        Token.new(TokenType.Semicolon, ";"),

        Token.new(TokenType.Let, "let"),
        Token.new(TokenType.Identifier, "result"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.Identifier, "add"),
        Token.new(TokenType.OpenParentheses, "("),
        Token.new(TokenType.Identifier, "five"),
        Token.new(TokenType.Comma, ","),
        Token.new(TokenType.Identifier, "ten"),
        Token.new(TokenType.CloseParentheses, ")"),
        Token.new(TokenType.Semicolon, ";"),

        Token.new(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
}

test "bool tokens" {
    const input =
        \\ let is_admin = false;
        \\ let is_user = true;
    ;
    var want = [_]Token{
        Token.new(TokenType.Let, "let"),
        Token.new(TokenType.Identifier, "is_admin"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.Bool, "false"),
        Token.new(TokenType.Semicolon, ";"),

        Token.new(TokenType.Let, "let"),
        Token.new(TokenType.Identifier, "is_user"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.Bool, "true"),
        Token.new(TokenType.Semicolon, ";"),
        Token.new(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
}

test "simple math operators" {
    const input = "+=-/*%<>";
    var want = [_]Token{
        Token.new(TokenType.Plus, "+"),
        Token.new(TokenType.Assign, "="),
        Token.new(TokenType.Minus, "-"),
        Token.new(TokenType.Divide, "/"),
        Token.new(TokenType.Multiply, "*"),
        Token.new(TokenType.Remainder, "%"),
        Token.new(TokenType.LessThan, "<"),
        Token.new(TokenType.GreaterThan, ">"),
        Token.new(TokenType.EndOfFile, "EOF"),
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
        Token.new(TokenType.Function, "fn"),
        Token.new(TokenType.Identifier, "avenger"),
        Token.new(TokenType.OpenParentheses, "("),
        Token.new(TokenType.Identifier, "is_cool"),
        Token.new(TokenType.CloseParentheses, ")"),
        Token.new(TokenType.OpenBracket, "{"),

        Token.new(TokenType.If, "if"),
        Token.new(TokenType.OpenParentheses, "("),
        Token.new(TokenType.Identifier, "is_cool"),
        Token.new(TokenType.CloseParentheses, ")"),
        Token.new(TokenType.OpenBracket, "{"),

        Token.new(TokenType.Return, "return"),
        Token.new(TokenType.Int, "1"),
        Token.new(TokenType.Semicolon, ";"),

        Token.new(TokenType.CloseBracket, "}"),
        Token.new(TokenType.Else, "else"),
        Token.new(TokenType.OpenBracket, "{"),

        Token.new(TokenType.Return, "return"),
        Token.new(TokenType.Int, "0"),
        Token.new(TokenType.Semicolon, ";"),

        Token.new(TokenType.CloseBracket, "}"),

        Token.new(TokenType.CloseBracket, "}"),
        Token.new(TokenType.EndOfFile, "EOF"),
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
        Token.new(TokenType.Equals, "=="),
        Token.new(TokenType.Assign, "="),

        Token.new(TokenType.LessThan, "<"),
        Token.new(TokenType.LessThanOrEquals, "<="),
        Token.new(TokenType.LessThan, "<"),

        Token.new(TokenType.Not, "!"),
        Token.new(TokenType.NotEquals, "!="),
        Token.new(TokenType.Not, "!"),

        Token.new(TokenType.GreaterThan, ">"),
        Token.new(TokenType.GreaterThanOrEquals, ">="),
        Token.new(TokenType.GreaterThan, ">"),
        Token.new(TokenType.EndOfFile, "EOF"),
    };

    try testLexer(input, &want);
}
