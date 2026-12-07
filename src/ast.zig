const token = @import("token.zig");
const Token = token.Token;
const TokenType = token.TokenType;

const INode = union(enum) {
    Expression: *IExpression,
    Statement: *IStatement,
    Program: *Program,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

const Program = struct {
    statements: []*IStatement,

    pub fn tokenLiteral(self: @This()) []const u8 {
        if (self.statements.len == 0) {
            return "";
        }

        return self.statements[0].tokenLiteral();
    }
};

const IStatement = union(enum) {
    LetStatement: *LetStatement,
    ReturnStatement: *ReturnStatement,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

const LetStatement = struct {
    token: *Token,
    identifier: *Identifier,
    expression: *IExpression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

const ReturnStatement = struct {
    token: *Token,
    expression: *IExpression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

const IExpression = union(enum) {
    Identifier: *Identifier,
    IntExpression: *IntExpression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

const Identifier = struct {
    token: *Token,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

const IntExpression = struct {
    token: *Token,
    expression: i32,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};
