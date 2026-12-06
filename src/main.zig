const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");
const repl = @import("repl.zig");
const Token = token.Token;
const TokenType = token.TokenType;

const linux_user = "USER";
const windows_user = "USERNAME";

pub fn main(init: std.process.Init) !void {
    var stdin_buf: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().readerStreaming(init.io, &stdin_buf);
    const in = &stdin_reader.interface;

    var stdout_buf: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writerStreaming(init.io, &stdout_buf);
    var out = &stdout_writer.interface;

    const user = init.environ_map.get(linux_user) orelse init.environ_map.get(windows_user) orelse "user";
    try out.print("Hello {s}! This is the Monkey Programming language!\n", .{user});
    try out.writeAll("Feel free to type in commands\n");
    try out.flush();

    try repl.Repl.start(in, out);
}
