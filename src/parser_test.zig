const std = @import("std");
const token = @import("token.zig");
const lexer = @import("lexer.zig");
const parser = @import("parser.zig");
const ast = @import("ast.zig");

const Parser = parser.Parser;
const Token = token.Token;
const TokenType = token.TokenType;
var allocator = std.testing.allocator;

test "let statement" {
    const input =
        \\ let x = 5;
        \\ let y = 10;
        \\ let secret = 272727;
    ;
    std.debug.print("🪚 Test input: {s}\n", .{input});

    var l = lexer.Lexer.init(input);
    var p = try Parser.init(&l, &allocator);
    defer p.deinit();
    var program = try p.parseProgram(&allocator);
    defer program.deinit();

    try testParserErrors(&p);
    try testProgram(&program, 3);

    const wantIdentifiers = [_][]const u8{ "x", "y", "secret" };
    for (wantIdentifiers, 0..) |identifier, i| {
        try testLetStatement(program.statements.items[i], identifier);
    }
}

test "return statement" {
    const input =
        \\ return = 3; 
        \\ return 70; 
        \\ return add(15, 3);
    ;
    std.debug.print("🪚 Test input: {s}\n", .{input});

    var l = lexer.Lexer.init(input);
    var p = try Parser.init(&l, &allocator);
    defer p.deinit();
    var program = try p.parseProgram(&allocator);
    defer program.deinit();

    try testParserErrors(&p);
    try testProgram(&program, 3);

    for (0..2) |i| {
        try testReturn(program.statements.items[i]);
    }
}

fn testReturn(statement: ast.IStatement) !void {
    try testStatementLiteral(statement, .Return);
    try testStatementType(statement, .Return);
}

fn testProgram(program: *ast.Program, wantStatements: usize) !void {
    std.testing.expectEqual(program.statements.items.len, wantStatements) catch |err| {
        std.testing.failPrintLine("program doesn't have the required number of statements");
        return err;
    };
}

fn testParserErrors(p: *Parser) !void {
    const errors = p.getErrors().items;
    if (errors.len == 0) {
        return;
    }

    std.testing.failPrint("parser had {d} errors:\n", .{errors.len});
    for (errors) |err| {
        std.testing.failPrint("parser error: {s}\n", .{err});
    }
    try std.testing.expectEqual(0, errors.len);
}

fn testLetStatement(statement: ast.IStatement, want_identifier: []const u8) !void {
    try testStatementLiteral(statement, .Let);
    try testStatementType(statement, .Let);
    try testIdentifier(statement.Let.identifier.tokenLiteral(), want_identifier);
}

fn testStatementType(statement: ast.IStatement, statement_type: ast.StatementType) !void {
    try std.testing.expectEqual(statement_type, @as(ast.StatementType, statement));
}

fn testStatementLiteral(statement: ast.IStatement, want_token_type: TokenType) !void {
    try std.testing.expectEqualStrings(want_token_type.toString(), statement.tokenLiteral());
}

fn testIdentifier(identifier: []const u8, want_identifier: []const u8) !void {
    try std.testing.expectEqualStrings(identifier, want_identifier);
}
