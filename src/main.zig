const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");
const Token = token.Token;
const TokenType = token.TokenType;

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    const input =
        \\ == =
        \\ <<=<
        \\ !!=!
        \\ >>=>
        \\
        \\
    ;
    var want = try std.ArrayList(Token).initCapacity(allocator, 0);
    defer want.deinit(allocator);

    try want.appendSlice(allocator, &[_]Token{
        Token.new(TokenType.Equals, ""),
        Token.new(TokenType.Assign, ""),

        Token.new(TokenType.LessThan, ""),
        Token.new(TokenType.LessThanOrEquals, ""),
        Token.new(TokenType.LessThan, ""),

        Token.new(TokenType.Not, ""),
        Token.new(TokenType.NotEquals, ""),
        Token.new(TokenType.Not, ""),

        Token.new(TokenType.GreaterThan, ""),
        Token.new(TokenType.GreaterThanOrEquals, ""),
        Token.new(TokenType.GreaterThan, ""),
    });

    try testLexer(input, want);
}

fn testLexer(input: []const u8, want: std.ArrayList(Token)) !void {
    var l = try lexer.Lexer.new(input, std.testing.allocator);
    defer l.deinit();

    for (want.items) |wantItem| {
        const got = try l.readToken();
        try std.testing.expectEqualSlices(u8, wantItem.type.toString(), got.type.toString());
        try std.testing.expectEqualSlices(u8, wantItem.literal, got.literal);
    }
}
