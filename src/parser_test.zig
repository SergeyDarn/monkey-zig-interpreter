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
    const statements_number = 3;
    std.debug.print("\nTest input: {s}\n", .{input});

    var l = lexer.Lexer.init(input);
    var p = try Parser.init(&l, &allocator);
    defer p.deinit();
    var program = try p.parseProgram(&allocator);
    defer program.deinit();

    try testParserErrors(&p, 0);
    try testProgram(&program, statements_number);

    const wantIdentifiers = [_][]const u8{ "x", "y", "secret" };
    for (wantIdentifiers, 0..) |identifier, i| {
        try testLetStatement(program.statements.items[i], identifier);
    }
}

test "return statement" {
    const input =
        \\ return 3; 
        \\ return 70; 
        \\ return add(15, 3);
    ;
    const statements_number = 3;
    std.debug.print("\nTest input: {s}\n", .{input});

    var l = lexer.Lexer.init(input);
    var p = try Parser.init(&l, &allocator);
    defer p.deinit();
    var program = try p.parseProgram(&allocator);
    defer program.deinit();

    try testParserErrors(&p, 0);
    try testProgram(&program, statements_number);

    for (0..2) |i| {
        try testReturn(program.statements.items[i]);
    }
}

test "errors" {
    const input =
        \\ let 3
        \\ let 70; 
        \\ let text 5
        \\ let;
    ;
    const statements_number = 4;
    std.debug.print("\nTest input: {s}\n", .{input});

    var l = lexer.Lexer.init(input);
    var p = try Parser.init(&l, &allocator);
    defer p.deinit();
    var program = try p.parseProgram(&allocator);
    defer program.deinit();

    try testParserErrors(&p, statements_number);
    try testProgram(&program, 0);
}

fn testReturn(statement: ast.IStatement) !void {
    try testStatementLiteral(statement, .Return);
    try testStatementType(statement, .Return);
}

fn testProgram(program: *ast.Program, want_statements: usize) !void {
    std.testing.expectEqual(want_statements, program.statements.items.len) catch |err| {
        std.testing.failPrintLine("program doesn't have the required number of statements");
        return err;
    };
}

fn testParserErrors(p: *Parser, want_errors: usize) !void {
    const errors = p.getErrors().items;

    std.testing.expectEqual(want_errors, errors.len) catch |mainErr| {
        std.testing.failPrint("wrong number of parser errors \n", .{});
        for (errors) |err| {
            std.testing.failPrint("got error: {s}\n", .{err});
        }

        return mainErr;
    };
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

