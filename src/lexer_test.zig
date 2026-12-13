const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");

const Token = token.Token;
const TokenType = token.TokenType;

fn testLexer(input: []const u8, want: []Token) !void {
    var l = lexer.Lexer.init(input);

    for (want) |want_token| {
        const got_token = l.nextToken();

        try std.testing.expectEqualSlices(u8, want_token.type.toString(), got_token.type.toString());
        try std.testing.expectEqualSlices(u8, want_token.literal, got_token.literal);
    }
}

test "one character tokens" {
    const input = "!+-/%=(){},;<>";
    var want = [_]Token{
        Token.init(.Not, "!"),
        Token.init(.Plus, "+"),
        Token.init(.Minus, "-"),
        Token.init(.Divide, "/"),
        Token.init(.Remainder, "%"),
        Token.init(.Assign, "="),
        Token.init(.OpenParentheses, "("),
        Token.init(.CloseParentheses, ")"),
        Token.init(.OpenBracket, "{"),
        Token.init(.CloseBracket, "}"),
        Token.init(.Comma, ","),
        Token.init(.Semicolon, ";"),
        Token.init(.LessThan, "<"),
        Token.init(.GreaterThan, ">"),
        Token.init(.EOF, "EOF"),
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
        Token.init(.Let, "let"),
        Token.init(.Identifier, "five"),
        Token.init(.Assign, "="),
        Token.init(.Int, "5"),
        Token.init(.Semicolon, ";"),

        Token.init(.Let, "let"),
        Token.init(.Identifier, "ten"),
        Token.init(.Assign, "="),
        Token.init(.Int, "10"),
        Token.init(.Semicolon, ";"),

        Token.init(.Let, "let"),
        Token.init(.Identifier, "add"),
        Token.init(.Assign, "="),
        Token.init(.Function, "fn"),
        Token.init(.OpenParentheses, "("),
        Token.init(.Identifier, "x"),
        Token.init(.Comma, ","),
        Token.init(.Identifier, "y"),
        Token.init(.CloseParentheses, ")"),
        Token.init(.OpenBracket, "{"),

        Token.init(.Identifier, "x"),
        Token.init(.Plus, "+"),
        Token.init(.Identifier, "y"),
        Token.init(.Semicolon, ";"),
        Token.init(.CloseBracket, "}"),
        Token.init(.Semicolon, ";"),

        Token.init(.Let, "let"),
        Token.init(.Identifier, "result"),
        Token.init(.Assign, "="),
        Token.init(.Identifier, "add"),
        Token.init(.OpenParentheses, "("),
        Token.init(.Identifier, "five"),
        Token.init(.Comma, ","),
        Token.init(.Identifier, "ten"),
        Token.init(.CloseParentheses, ")"),
        Token.init(.Semicolon, ";"),

        Token.init(.EOF, "EOF"),
    };

    try testLexer(input, &want);
}

test "bool tokens" {
    const input =
        \\ let is_admin = false;
        \\ let is_user = true;
    ;
    var want = [_]Token{
        Token.init(.Let, "let"),
        Token.init(.Identifier, "is_admin"),
        Token.init(.Assign, "="),
        Token.init(.Bool, "false"),
        Token.init(.Semicolon, ";"),

        Token.init(.Let, "let"),
        Token.init(.Identifier, "is_user"),
        Token.init(.Assign, "="),
        Token.init(.Bool, "true"),
        Token.init(.Semicolon, ";"),
        Token.init(.EOF, "EOF"),
    };

    try testLexer(input, &want);
}

test "simple math operators" {
    const input = "+=-/*%<>";
    var want = [_]Token{
        Token.init(.Plus, "+"),
        Token.init(.Assign, "="),
        Token.init(.Minus, "-"),
        Token.init(.Divide, "/"),
        Token.init(.Multiply, "*"),
        Token.init(.Remainder, "%"),
        Token.init(.LessThan, "<"),
        Token.init(.GreaterThan, ">"),
        Token.init(.EOF, "EOF"),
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
        Token.init(.Function, "fn"),
        Token.init(.Identifier, "avenger"),
        Token.init(.OpenParentheses, "("),
        Token.init(.Identifier, "is_cool"),
        Token.init(.CloseParentheses, ")"),
        Token.init(.OpenBracket, "{"),

        Token.init(.If, "if"),
        Token.init(.OpenParentheses, "("),
        Token.init(.Identifier, "is_cool"),
        Token.init(.CloseParentheses, ")"),
        Token.init(.OpenBracket, "{"),

        Token.init(.Return, "return"),
        Token.init(.Int, "1"),
        Token.init(.Semicolon, ";"),

        Token.init(.CloseBracket, "}"),
        Token.init(.Else, "else"),
        Token.init(.OpenBracket, "{"),

        Token.init(.Return, "return"),
        Token.init(.Int, "0"),
        Token.init(.Semicolon, ";"),

        Token.init(.CloseBracket, "}"),

        Token.init(.CloseBracket, "}"),
        Token.init(.EOF, "EOF"),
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
        Token.init(.Equals, "=="),
        Token.init(.Assign, "="),

        Token.init(.LessThan, "<"),
        Token.init(.LessThanOrEquals, "<="),
        Token.init(.LessThan, "<"),

        Token.init(.Not, "!"),
        Token.init(.NotEquals, "!="),
        Token.init(.Not, "!"),

        Token.init(.GreaterThan, ">"),
        Token.init(.GreaterThanOrEquals, ">="),
        Token.init(.GreaterThan, ">"),
        Token.init(.EOF, "EOF"),
    };

    try testLexer(input, &want);
}
