const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");

const Token = token.Token;
const TokenType = token.TokenType;

fn testLexer(input: []const u8, want: []Token) !void {
    var l = lexer.Lexer.init(input);

    for (want) |want_token| {
        const got_token = try l.nextToken();

        try std.testing.expectEqualSlices(u8, want_token.type.toString(), got_token.type.toString());
        try std.testing.expectEqualSlices(u8, want_token.literal, got_token.literal);
    }
}

test "one character tokens" {
    const input = "!+-/%=(){},;<>";
    var want = [_]Token{
        Token.init(TokenType.Not, "!"),
        Token.init(TokenType.Plus, "+"),
        Token.init(TokenType.Minus, "-"),
        Token.init(TokenType.Divide, "/"),
        Token.init(TokenType.Remainder, "%"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.OpenParentheses, "("),
        Token.init(TokenType.CloseParentheses, ")"),
        Token.init(TokenType.OpenBracket, "{"),
        Token.init(TokenType.CloseBracket, "}"),
        Token.init(TokenType.Comma, ","),
        Token.init(TokenType.Semicolon, ";"),
        Token.init(TokenType.LessThan, "<"),
        Token.init(TokenType.GreaterThan, ">"),
        Token.init(TokenType.EOF, "EOF"),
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
        Token.init(TokenType.Let, "let"),
        Token.init(TokenType.Identifier, "five"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.Int, "5"),
        Token.init(TokenType.Semicolon, ";"),

        Token.init(TokenType.Let, "let"),
        Token.init(TokenType.Identifier, "ten"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.Int, "10"),
        Token.init(TokenType.Semicolon, ";"),

        Token.init(TokenType.Let, "let"),
        Token.init(TokenType.Identifier, "add"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.Function, "fn"),
        Token.init(TokenType.OpenParentheses, "("),
        Token.init(TokenType.Identifier, "x"),
        Token.init(TokenType.Comma, ","),
        Token.init(TokenType.Identifier, "y"),
        Token.init(TokenType.CloseParentheses, ")"),
        Token.init(TokenType.OpenBracket, "{"),

        Token.init(TokenType.Identifier, "x"),
        Token.init(TokenType.Plus, "+"),
        Token.init(TokenType.Identifier, "y"),
        Token.init(TokenType.Semicolon, ";"),
        Token.init(TokenType.CloseBracket, "}"),
        Token.init(TokenType.Semicolon, ";"),

        Token.init(TokenType.Let, "let"),
        Token.init(TokenType.Identifier, "result"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.Identifier, "add"),
        Token.init(TokenType.OpenParentheses, "("),
        Token.init(TokenType.Identifier, "five"),
        Token.init(TokenType.Comma, ","),
        Token.init(TokenType.Identifier, "ten"),
        Token.init(TokenType.CloseParentheses, ")"),
        Token.init(TokenType.Semicolon, ";"),

        Token.init(TokenType.EOF, "EOF"),
    };

    try testLexer(input, &want);
}

test "bool tokens" {
    const input =
        \\ let is_admin = false;
        \\ let is_user = true;
    ;
    var want = [_]Token{
        Token.init(TokenType.Let, "let"),
        Token.init(TokenType.Identifier, "is_admin"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.Bool, "false"),
        Token.init(TokenType.Semicolon, ";"),

        Token.init(TokenType.Let, "let"),
        Token.init(TokenType.Identifier, "is_user"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.Bool, "true"),
        Token.init(TokenType.Semicolon, ";"),
        Token.init(TokenType.EOF, "EOF"),
    };

    try testLexer(input, &want);
}

test "simple math operators" {
    const input = "+=-/*%<>";
    var want = [_]Token{
        Token.init(TokenType.Plus, "+"),
        Token.init(TokenType.Assign, "="),
        Token.init(TokenType.Minus, "-"),
        Token.init(TokenType.Divide, "/"),
        Token.init(TokenType.Multiply, "*"),
        Token.init(TokenType.Remainder, "%"),
        Token.init(TokenType.LessThan, "<"),
        Token.init(TokenType.GreaterThan, ">"),
        Token.init(TokenType.EOF, "EOF"),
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
        Token.init(TokenType.Function, "fn"),
        Token.init(TokenType.Identifier, "avenger"),
        Token.init(TokenType.OpenParentheses, "("),
        Token.init(TokenType.Identifier, "is_cool"),
        Token.init(TokenType.CloseParentheses, ")"),
        Token.init(TokenType.OpenBracket, "{"),

        Token.init(TokenType.If, "if"),
        Token.init(TokenType.OpenParentheses, "("),
        Token.init(TokenType.Identifier, "is_cool"),
        Token.init(TokenType.CloseParentheses, ")"),
        Token.init(TokenType.OpenBracket, "{"),

        Token.init(TokenType.Return, "return"),
        Token.init(TokenType.Int, "1"),
        Token.init(TokenType.Semicolon, ";"),

        Token.init(TokenType.CloseBracket, "}"),
        Token.init(TokenType.Else, "else"),
        Token.init(TokenType.OpenBracket, "{"),

        Token.init(TokenType.Return, "return"),
        Token.init(TokenType.Int, "0"),
        Token.init(TokenType.Semicolon, ";"),

        Token.init(TokenType.CloseBracket, "}"),

        Token.init(TokenType.CloseBracket, "}"),
        Token.init(TokenType.EOF, "EOF"),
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
        Token.init(TokenType.Equals, "=="),
        Token.init(TokenType.Assign, "="),

        Token.init(TokenType.LessThan, "<"),
        Token.init(TokenType.LessThanOrEquals, "<="),
        Token.init(TokenType.LessThan, "<"),

        Token.init(TokenType.Not, "!"),
        Token.init(TokenType.NotEquals, "!="),
        Token.init(TokenType.Not, "!"),

        Token.init(TokenType.GreaterThan, ">"),
        Token.init(TokenType.GreaterThanOrEquals, ">="),
        Token.init(TokenType.GreaterThan, ">"),
        Token.init(TokenType.EOF, "EOF"),
    };

    try testLexer(input, &want);
}
