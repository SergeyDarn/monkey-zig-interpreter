const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");
const Token = token.Token;
const TokenType = token.TokenType;

fn print(data: []u32) void {
    for (data) |value| {
        std.debug.print("value {}", .{value});
    }
}

pub fn main() !void {
    var dataYo = [_]u32{ 1, 2, 4 };

    print(&dataYo);
}
