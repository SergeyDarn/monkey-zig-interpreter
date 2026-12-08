const std = @import("std");
const lexer = @import("lexer.zig");
const token = @import("token.zig");
const TokenType = token.TokenType;

pub const Repl = struct {
    pub fn start(in: *std.Io.Reader, out: *std.Io.Writer) !void {
        while (true) {
            const input = try in.takeDelimiter('\n') orelse return;
            var l = lexer.Lexer.init(input);

            var tok = try l.nextToken();
            while (tok.type != TokenType.EOF) : (tok = try l.nextToken()) {
                try out.print("{{type: {q}, literal: {q} }}\n", .{ tok.type.toString(), tok.literal });
            }

            try out.writeAll("\n");
            try out.flush();
        }
    }
};
