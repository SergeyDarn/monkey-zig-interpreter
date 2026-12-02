const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");

const Token = token.Token;
const TokenType = token.TokenType;

fn testLexer(input: []const u8, want: []Token) !void {
    var l = try lexer.Lexer.new(input, std.testing.allocator);

    for (want) |wantItem| {
        const got = try l.readToken();
        try std.testing.expectEqualSlices(u8, wantItem.type.toString(), got.type.toString());
        try std.testing.expectEqualSlices(u8, wantItem.literal, got.literal);
    }
}

test "one character tokens" {
    const input = "!+-/%=(){},;<>";
    const allocator = std.testing.allocator;
    var want = [_]Token{
        try Token.new(TokenType.Not, "!", allocator),
        try Token.new(TokenType.Plus, "+", allocator),
        try Token.new(TokenType.Minus, "-", allocator),
        try Token.new(TokenType.Divide, "/", allocator),
        try Token.new(TokenType.Remainder, "%", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.OpenParentheses, "(", allocator),
        try Token.new(TokenType.CloseParentheses, ")", allocator),
        try Token.new(TokenType.OpenBracket, "{", allocator),
        try Token.new(TokenType.CloseBracket, "}", allocator),
        try Token.new(TokenType.Comma, ",", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),
        try Token.new(TokenType.LessThan, "<", allocator),
        try Token.new(TokenType.GreaterThan, ">", allocator),
        try Token.new(TokenType.EndOfFile, "EOF", allocator),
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
    const allocator = std.testing.allocator;
    var want = [_]Token{
        try Token.new(TokenType.Let, "let", allocator),
        try Token.new(TokenType.Identifier, "five", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.Int, "5", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),

        try Token.new(TokenType.Let, "let", allocator),
        try Token.new(TokenType.Identifier, "ten", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.Int, "10", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),

        try Token.new(TokenType.Let, "let", allocator),
        try Token.new(TokenType.Identifier, "add", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.Function, "fn", allocator),
        try Token.new(TokenType.OpenParentheses, "(", allocator),
        try Token.new(TokenType.Identifier, "x", allocator),
        try Token.new(TokenType.Comma, ",", allocator),
        try Token.new(TokenType.Identifier, "y", allocator),
        try Token.new(TokenType.CloseParentheses, ")", allocator),
        try Token.new(TokenType.OpenBracket, "{", allocator),

        try Token.new(TokenType.Identifier, "x", allocator),
        try Token.new(TokenType.Plus, "+", allocator),
        try Token.new(TokenType.Identifier, "y", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),
        try Token.new(TokenType.CloseBracket, "}", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),

        try Token.new(TokenType.Let, "let", allocator),
        try Token.new(TokenType.Identifier, "result", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.Identifier, "add", allocator),
        try Token.new(TokenType.OpenParentheses, "(", allocator),
        try Token.new(TokenType.Identifier, "five", allocator),
        try Token.new(TokenType.Comma, ",", allocator),
        try Token.new(TokenType.Identifier, "ten", allocator),
        try Token.new(TokenType.CloseParentheses, ")", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),

        try Token.new(TokenType.EndOfFile, "EOF", allocator),
    };

    try testLexer(input, &want);
}

test "bool tokens" {
    const input =
        \\ let is_admin = false;
        \\ let is_user = true;
    ;
    const allocator = std.testing.allocator;
    var want = [_]Token{
        try Token.new(TokenType.Let, "let", allocator),
        try Token.new(TokenType.Identifier, "is_admin", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.Bool, "false", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),

        try Token.new(TokenType.Let, "let", allocator),
        try Token.new(TokenType.Identifier, "is_user", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.Bool, "true", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),
    };

    try testLexer(input, &want);
}

test "simple math operators" {
    const input = "+=-/*%<>";
    const allocator = std.testing.allocator;
    var want = [_]Token{
        try Token.new(TokenType.Plus, "+", allocator),
        try Token.new(TokenType.Assign, "=", allocator),
        try Token.new(TokenType.Minus, "-", allocator),
        try Token.new(TokenType.Divide, "/", allocator),
        try Token.new(TokenType.Multiply, "*", allocator),
        try Token.new(TokenType.Remainder, "%", allocator),
        try Token.new(TokenType.LessThan, "<", allocator),
        try Token.new(TokenType.GreaterThan, ">", allocator),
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
    const allocator = std.testing.allocator;
    var want = [_]Token{
        try Token.new(TokenType.Function, "fn", allocator),
        try Token.new(TokenType.Identifier, "avenger", allocator),
        try Token.new(TokenType.OpenParentheses, "(", allocator),
        try Token.new(TokenType.Identifier, "is_cool", allocator),
        try Token.new(TokenType.CloseParentheses, ")", allocator),
        try Token.new(TokenType.OpenBracket, "{", allocator),

        try Token.new(TokenType.If, "if", allocator),
        try Token.new(TokenType.OpenParentheses, "(", allocator),
        try Token.new(TokenType.Identifier, "is_cool", allocator),
        try Token.new(TokenType.CloseParentheses, ")", allocator),
        try Token.new(TokenType.OpenBracket, "{", allocator),

        try Token.new(TokenType.Return, "return", allocator),
        try Token.new(TokenType.Int, "1", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),

        try Token.new(TokenType.CloseBracket, "}", allocator),
        try Token.new(TokenType.Else, "else", allocator),
        try Token.new(TokenType.OpenBracket, "{", allocator),

        try Token.new(TokenType.Return, "return", allocator),
        try Token.new(TokenType.Int, "0", allocator),
        try Token.new(TokenType.Semicolon, ";", allocator),

        try Token.new(TokenType.CloseBracket, "}", allocator),

        try Token.new(TokenType.CloseBracket, "}", allocator),
        try Token.new(TokenType.EndOfFile, "EOF", allocator),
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
    const allocator = std.testing.allocator;
    var want = [_]Token{
        try Token.new(TokenType.Equals, "==", allocator),
        try Token.new(TokenType.Assign, "=", allocator),

        try Token.new(TokenType.LessThan, "<", allocator),
        try Token.new(TokenType.LessThanOrEquals, "<=", allocator),
        try Token.new(TokenType.LessThan, "<", allocator),

        try Token.new(TokenType.Not, "!", allocator),
        try Token.new(TokenType.NotEquals, "!=", allocator),
        try Token.new(TokenType.Not, "!", allocator),

        try Token.new(TokenType.GreaterThan, ">", allocator),
        try Token.new(TokenType.GreaterThanOrEquals, ">=", allocator),
        try Token.new(TokenType.GreaterThan, ">", allocator),
    };

    try testLexer(input, &want);
}
