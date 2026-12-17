const std = @import("std");
const lexer = @import("lexer.zig");
const token = @import("token.zig");
const ast = @import("ast.zig");

pub const Parser = struct {
    lexer: *lexer.Lexer,
    cur_token: token.Token,
    next_token: token.Token,
    errors: std.ArrayList([]const u8),
    allocator: *std.mem.Allocator,

    pub fn init(l: *lexer.Lexer, allocator: *std.mem.Allocator) !@This() {
        const errors = try std.ArrayList([]const u8).initCapacity(allocator.*, 0);

        return .{
            .lexer = l,
            .cur_token = l.nextToken(),
            .next_token = l.nextToken(),
            .errors = errors,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *@This()) void {
        for (self.errors.items) |err| {
            self.allocator.*.free(err);
        }
        self.errors.deinit(self.allocator.*);
    }

    pub fn parseProgram(self: *@This(), allocator: *std.mem.Allocator) !ast.Program {
        var program = try ast.Program.init(allocator);

        while (self.cur_token.type != .EOF) {
            const statement = try self.parseStatement();
            if (statement) |value| {
                try program.addStatement(value);
            }

            self.next();
        }

        return program;
    }

    pub fn getErrors(self: @This()) std.ArrayList([]const u8) {
        return self.errors;
    }

    fn parseStatement(self: *@This()) !?ast.IStatement {
        std.debug.print("🪚 cur_token: {s}\n", .{self.cur_token.literal});
        std.debug.print("🪚 next_token: {s}\n", .{self.next_token.literal});

        return switch (self.cur_token.type) {
            .Let => self.parseLetStatement(),
            .Return => self.parseReturnStatement(),
            else => {
                try self.addError("couldn't parse statement - no parser for token type={s} literal={s}", .{
                    self.cur_token.type.toString(),
                    self.cur_token.literal,
                });
                self.skipStatement();
                return null;
            },
        };
    }

    fn parseLetStatement(self: *@This()) !?ast.IStatement {
        const letToken = self.cur_token;

        if (!try self.expectNext(.Identifier)) {
            self.skipStatement();
            return null;
        }

        const identifier = ast.Identifier{ .token = self.cur_token };

        if (!try self.expectNext(.Assign)) {
            self.skipStatement();
            return null;
        }

        self.skipStatement();

        // if expectExpression
        // statement.Expression = p.parseExpression()

        // if !p.expectNext(token.Semicolon) {
        // p.skipStatement()
        // return
        // }

        return ast.IStatement{ .Let = ast.LetStatement{
            .token = letToken,
            .identifier = identifier,
        } };
    }

    fn parseReturnStatement(self: *@This()) !?ast.IStatement {
        const statement = ast.ReturnStatement{ .token = self.cur_token };

        // if expectExpression
        //
        // if (!try self.expectNext(.Semicolon)) {
        //     self.skipStatement();
        //     return null;
        // }

        self.skipStatement();

        return ast.IStatement{ .Return = statement };
    }

    fn parseExpression(self: *@This()) ?ast.Expression {
        return switch (self.cur_token.type) {
            .Int => self.parseIntExpression(),
            else => {
                try self.addError("couldn't parse expression - no parser for token type={s} literal={s}", .{
                    self.cur_token.type,
                    self.cur_token.literal,
                });
                return null;
            },
        };
    }

    fn parseIntExpression(self: @This()) ast.IntExpression {
        return ast.IntExpression{ .token = self.cur_token };
    }

    fn expectNext(self: *@This(), token_type: token.TokenType) !bool {
        if (token_type != self.next_token.type) {
            try self.addError("expected next token {s}, but got {s}. current token {s}", .{
                token_type.toString(),
                self.next_token.type.toString(),
                self.cur_token.type.toString(),
            });
            return false;
        }

        self.next();
        return true;
    }

    fn next(self: *@This()) void {
        self.cur_token = self.next_token;
        self.next_token = self.lexer.nextToken();
    }

    fn addError(self: *@This(), comptime fmt: []const u8, args: anytype) !void {
        const err = try self.allocator.*.print(fmt, args);

        try self.errors.append(self.allocator.*, err);
    }

    fn skipStatement(self: *@This()) void {
        while (true) {
            const is_current_semicolon = self.cur_token.type == .Semicolon;
            const is_next_eof = self.next_token.type == .EOF;
            const is_next_let = self.next_token.type == .Let;
            const is_next_return = self.next_token.type == .Return;
            if (is_current_semicolon or is_next_eof or is_next_let or is_next_return) {
                break;
            }

            self.next();
        }
    }
};
