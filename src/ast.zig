const token = @import("token.zig");
const Token = token.Token;
const TokenType = token.TokenType;

const Program = struct { statements: []*Statement };

const Node = union(enum) {
    Expression: *Expression,
    Statement: *Statement,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

const Statement = union(enum) {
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
    expression: *Expression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

const ReturnStatement = struct {
    token: *Token,
    expression: *Expression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};

const Expression = union(enum) {
    IntExpression: *IntExpression,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return switch (self) {
            inline else => |impl| return impl.tokenLiteral(),
        };
    }
};

const IntExpression = struct {
    token: *Token,
    expression: i32,

    pub fn tokenLiteral(self: @This()) []const u8 {
        return self.token.literal;
    }
};
