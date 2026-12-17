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
    const want_statements = 3;
    const want_errors = 0;
    std.debug.print("\nTest input: {s}\n", .{input});

    var program = try initProgram(.{
        .input = input,
        .want_statements = want_statements,
        .want_errors = want_errors,
        .allocator = &allocator,
    });
    defer program.parser.deinit();
    defer program.program.deinit();

    const want_identifiers = [_][]const u8{ "x", "y", "secret" };
    for (want_identifiers, 0..) |want_identifier, i| {
        try testLetStatement(want_identifier, program.program.statements.items[i]);
    }
}

test "return statement" {
    const input =
        \\ return 3; 
        \\ return 70; 
        \\ return add(15, 3);
    ;
    const want_statements = 3;
    const want_errors = 0;
    std.debug.print("\nTest input: {s}\n", .{input});

    var program = try initProgram(.{
        .input = input,
        .want_statements = want_statements,
        .want_errors = want_errors,
        .allocator = &allocator,
    });
    defer program.parser.deinit();
    defer program.program.deinit();

    for (0..2) |i| {
        try testReturn(program.program.statements.items[i]);
    }
}

test "errors" {
    const input =
        \\ let 3
        \\ let 70; 
        \\ let text 5
        \\ let;
    ;
    const want_statements = 0;
    const want_errors = 4;
    std.debug.print("\nTest input: {s}\n", .{input});

    var program = try initProgram(.{
        .input = input,
        .want_statements = want_statements,
        .want_errors = want_errors,
        .allocator = &allocator,
    });
    program.parser.deinit();
    program.program.deinit();
}

fn initProgram(opts: struct {
    input: []const u8,
    want_errors: usize,
    want_statements: usize,
    allocator: *std.mem.Allocator,
}) !struct {
    parser: Parser,
    program: ast.Program,
} {
    var l = lexer.Lexer.init(opts.input);
    var p = try Parser.init(&l, opts.allocator);
    var program = try p.parseProgram(opts.allocator);

    try testParserErrors(opts.want_errors, &p);
    try testProgram(opts.want_statements, &program);

    return .{
        .parser = p,
        .program = program,
    };
}

fn testReturn(got_statement: ast.IStatement) !void {
    try testStatementLiteral(.Return, got_statement);
    try testStatementType(.Return, got_statement);
}

fn testProgram(want_statements: usize, program: *ast.Program) !void {
    std.testing.expectEqual(want_statements, program.statements.items.len) catch |err| {
        std.testing.failPrintLine("program doesn't have the required number of statements");
        return err;
    };
}

fn testParserErrors(want_errors: usize, p: *Parser) !void {
    const errors = p.getErrors().items;

    std.testing.expectEqual(want_errors, errors.len) catch |mainErr| {
        std.testing.failPrint("wrong number of parser errors \n", .{});
        for (errors) |err| {
            std.testing.failPrint("got error: {s}\n", .{err});
        }

        return mainErr;
    };
}

fn testLetStatement(want_identifier: []const u8, got_statement: ast.IStatement) !void {
    try testStatementLiteral(.Let, got_statement);
    try testStatementType(.Let, got_statement);
    try testIdentifier(want_identifier, got_statement.Let.identifier.tokenLiteral());
}

fn testStatementType(want_statement_type: ast.StatementType, got_statement: ast.IStatement) !void {
    try std.testing.expectEqual(want_statement_type, @as(ast.StatementType, got_statement));
}

fn testStatementLiteral(want_token_type: TokenType, got_statement: ast.IStatement) !void {
    try std.testing.expectEqualStrings(want_token_type.toString(), got_statement.tokenLiteral());
}

fn testIdentifier(want_identifier: []const u8, got_identifier: []const u8) !void {
    try std.testing.expectEqualStrings(got_identifier, want_identifier);
}
