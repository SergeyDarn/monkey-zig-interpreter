const std = @import("std");
const token = @import("token.zig");
const Token = token.Token;
const TokenType = token.TokenType;

pub const INode = union(enum) {
    expression: IExpression,
    statement: IStatement,
    program: Program,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

pub const Program = struct {
    statements: std.ArrayList(IStatement),
    allocator: *std.mem.Allocator,

    pub fn init(allocator: *std.mem.Allocator) !@This() {
        const statements = try std.ArrayList(IStatement).initCapacity(allocator.*, 1);

        return .{
            .statements = statements,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *@This()) void {
        self.statements.deinit(self.allocator.*);
    }

    pub fn addStatement(self: *@This(), statement: IStatement) !void {
        try self.statements.append(self.allocator.*, statement);
    }

    pub fn tokenLiteral(self: @This()) []const u8 {
        if (self.statements.len == 0) {
            return "";
        }

        return self.statements[0].tokenLiteral();
    }
};

pub const StatementType = enum {
    Let,
    Return,
};

pub const IStatement = union(StatementType) {
    Let: LetStatement,
    Return: ReturnStatement,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

pub const LetStatement = struct {
    token: Token,
    identifier: Identifier,
    // expression: *IExpression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

pub const ReturnStatement = struct {
    token: Token,
    // expression: *IExpression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

pub const ExpressionType = enum {
    identifier,
    int,
};

pub const IExpression = union(ExpressionType) {
    identifier: Identifier,
    int: IntExpression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

pub const Identifier = struct {
    token: Token,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

pub const IntExpression = struct {
    token: Token,
    expression: i32,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};
