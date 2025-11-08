//! Part I
//! There's something remarkable about the eggshell you hatched from.
//! Faintly glowing dots and lines cover its entire surface.
//! Even stranger is the fact that you understand what they mean!
//! Is it a unique language that all members of your species are born knowing?
//! After taking a closer look, it turns out that the eggshell has three separate sections.
//! Each section contains a list of names and a list of instructions specifying how to navigate through the list of names.
//! Before executing the first instruction, you are at the first name of the list.
//! Each instruction begins with the letter `R` or `L`, followed by a certain number,
//! which simply indicates how many positions to move to the `R`ight or to the `L`eft from your current position.
//! You're taking a closer look at the first section ( your notes ).
//! The description says that if you can't follow the full instruction without going off the list,
//! you do as many moves as you can to stay on it.
//! For example, if the next instruction is `L3`
//! and you are at the second name of the list, you move only one position to the left.
//! The description additionally states that the name you land on at the end of the entire process represents the name of the dragonduck inside the egg! So, you're a dragonduck, and you'll find out your name soon!

// imports
const std = @import("std");
const tokenizeAny = std.mem.tokenizeAny;
const maxInt = std.math.maxInt;
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;

// type aliases
pub const str = []const u8;

// exports
pub const input = Input.parse(Input.raw) catch @compileError("failed to parse input/quest1.txt");

// types
pub const Instruction = struct {
    direction: enum { Left, Right },
    steps: usize,
};
pub const Input = struct {
    names: [name_count]str,
    instructions: [instruction_count]Instruction,
    pub const raw = @embedFile("input/quest1.txt");
    pub const name_count = 10;
    pub const instruction_count = 11;
    fn parse(s: str) !@This() {
        @setEvalBranchQuota(maxInt(u11));

        var lines = tokenizeAny(u8, s, "\n");

        var names: [name_count]str = undefined;
        {
            const line = lines.next() orelse return error.MissingNameLine;
            var iter = tokenizeAny(u8, line, ",");
            var j: usize = 0;
            while (iter.next()) |name| : (j += 1) {
                if (j >= names.len) break;
                names[j] = name;
            }
        }

        var instructions: [instruction_count]Instruction = undefined;
        {
            const line = lines.next() orelse return error.MissingInstructionsLine;
            var iter = tokenizeAny(u8, line, ",");
            var j: usize = 0;
            while (iter.next()) |instruction| : (j += 1) {
                if (j >= instructions.len) break;
                instructions[j] = .{
                    .direction = switch (instruction[0]) {
                        'L' => .Left,
                        'R' => .Right,
                        else => return error.InvalidDirection,
                    },
                    .steps = try std.fmt.parseInt(usize, instruction[1..], 10),
                };
            }
        }

        return .{
            .names = names,
            .instructions = instructions,
        };
    }
};

pub fn solution() void {}

test "constants" {
    _ = Input.raw;
    _ = input;
}
test "parse" {
    _ = input;
    const expected_input = Input{
        .names = [_]str{
            "Durnzyth",
            "Eadverax",
            "Pyrparth",
            "Thyrostor",
            "Erasrax",
            "Lazidris",
            "Ardendar",
            "Thalaxar",
            "Naldaes",
            "Agnarxeth",
        },
        .instructions = [_]Instruction{
            .{ .direction = .Left, .steps = 4 },
            .{ .direction = .Right, .steps = 5 },
            .{ .direction = .Left, .steps = 5 },
            .{ .direction = .Right, .steps = 7 },
            .{ .direction = .Left, .steps = 1 },
            .{ .direction = .Right, .steps = 9 },
            .{ .direction = .Left, .steps = 1 },
            .{ .direction = .Right, .steps = 6 },
            .{ .direction = .Left, .steps = 1 },
            .{ .direction = .Right, .steps = 2 },
            .{ .direction = .Left, .steps = 3 },
        },
    };
    for (expected_input.names, input.names) |expected, actual| {
        try expect(std.mem.eql(u8, expected, actual));
    }
    for (expected_input.instructions, input.instructions) |expected, actual| {
        try expectEqual(expected, actual);
    }
}
