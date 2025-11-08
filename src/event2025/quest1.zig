const std = @import("std");
const slice_eql = std.mem.eql;
const tokenizeAny = std.mem.tokenizeAny;
const maxInt = std.math.maxInt;
const minInt = std.math.minInt;
const clamp = std.math.clamp;
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;

pub const solution = struct {
    /// There's something remarkable about the eggshell you hatched from.
    /// Faintly glowing dots and lines cover its entire surface.
    /// Even stranger is the fact that you understand what they mean!
    /// Is it a unique language that all members of your species are born knowing?
    /// After taking a closer look, it turns out that the eggshell has three separate sections.
    /// Each section contains a list of names and a list of instructions specifying how to navigate through the list of names.
    /// Before executing the first instruction, you are at the first name of the list.
    /// Each instruction begins with the letter `R` or `L`, followed by a certain number,
    /// which simply indicates how many positions to move to the `R`ight or to the `L`eft from your current position.
    /// You're taking a closer look at the first section ( your notes ).
    /// The description says that if you can't follow the full instruction without going off the list,
    /// you do as many moves as you can to stay on it.
    /// For example, if the next instruction is `L3`
    /// and you are at the second name of the list, you move only one position to the left.
    /// The description additionally states that the name you land on at the end of the entire process represents the name of the dragonduck inside the egg! So, you're a dragonduck, and you'll find out your name soon!
    pub const part1 = struct {
        pub const actual = execute();
        pub const expected: []const u8 = "Ardendar";
        pub fn execute() str {
            const names, const instructions = input(.Part1).asTuple();
            var i: usize = 0;
            for (instructions) |instruction| i = @intCast(clamp(
                @as(i128, i) + instruction.offset(),
                minInt(usize),
                names.len - 1,
            ));
            return names[i];
        }
    };

    /// # Part II
    /// Your given name and your place within the dragonduck species has become clear. As you move on to the next part, your curiosity grows and a sense of purpose stirs within you.
    /// This time, the challenge presents you with a list of names to arrange in a closed circle. Each name connects to the next, and the final name loops back to the first, forming an unbroken ring. You can move around the circle as you like, going clockwise or counterclockwise and completing multiple laps if needed.
    /// The instructions say that you will find one of your parents' names by correctly navigating this circular arrangement.
    /// Example based on the following notes:
    /// `Vyrdax,Drakzyph,Fyrryn,Elarzris`
    /// `R3,L2,R3,L1`
    /// The names create the following shape when placed in a closed circle:
    /// ```text
    ///        Vyrdax
    ///      /        \
    ///     /          \
    /// Elarzris    Drakzyph
    ///     \          /
    ///      \        /
    ///        Fyrryn
    /// ```
    /// Start at the first name on the list: Vyrdax. The first instruction is
    ///  R3
    /// , so you move three positions to the right (clockwise), landing on Elarzris.
    /// The next instruction is
    ///  L2
    /// , so you move two positions to the left (counterclockwise), stopping at Drakzyph.
    /// The following instruction is
    ///  R3
    /// , moving you three places to the right, bringing you back to Vyrdax.
    /// The final instruction is
    ///  L1
    /// , shifting you one position to the left, ending the process at
    ///  Elarzris
    /// . This would be the name of your first parent for this example.
    pub const part2 = struct {
        pub const actual = execute();
        pub const expected: []const u8 = "";
        pub fn execute() str {
            const names, const instructions = input(.Part2).asTuple();
            _ = names;
            _ = instructions;
            unreachable;
        }
    };
};

pub const str = []const u8;

pub const Instruction = struct {
    direction: enum { Left, Right },
    steps: usize,
    pub fn offset(self: *const @This()) i128 {
        const steps: i128 = @intCast(self.steps);
        const output: i128 = switch (self.direction) {
            .Left => -steps,
            .Right => steps,
        };
        return output;
    }
};

pub const Part = enum {
    Part1,
    Part2,
};

pub fn input(comptime part: Part) *const Input(part) {
    return &Input(part).parsed;
}

pub fn Input(part: Part) type {
    const prefix = "input/quest1part";
    const suffix = ".txt";
    const name_count, const instruction_count, const path, const parse_evaluation_branch_quota = switch (part) {
        .Part1 => .{ 10, 11, prefix ++ "1" ++ suffix, maxInt(u11) },
        .Part2 => .{ 20, 29, prefix ++ "2" ++ suffix, maxInt(u12) },
    };
    return struct {
        pub const raw = @embedFile(path);
        const parsed = Input(part).parse(raw) catch @compileError("failed to parse " ++ path);

        names: [name_count]str,
        instructions: [instruction_count]Instruction,

        fn asTuple(self: *const @This()) struct { *const [name_count]str, *const [instruction_count]Instruction } {
            return .{ &self.names, &self.instructions };
        }

        fn parse(s: str) !@This() {
            @setEvalBranchQuota(parse_evaluation_branch_quota);

            var lines = tokenizeAny(u8, s, "\n");

            var names: [name_count]str = undefined;
            {
                const line = lines.next() orelse return error.MissingNameLine;
                var iter = tokenizeAny(u8, line, ",");
                var j: usize = 0;
                while (iter.next()) |name| : (j += 1)
                    names[j] = name;
            }

            var instructions: [instruction_count]Instruction = undefined;
            {
                const line = lines.next() orelse return error.MissingInstructionsLine;
                var iter = tokenizeAny(u8, line, ",");
                var j: usize = 0;
                while (iter.next()) |instruction| : (j += 1)
                    instructions[j] = .{
                        .direction = switch (instruction[0]) {
                            'L' => .Left,
                            'R' => .Right,
                            else => return error.InvalidDirection,
                        },
                        .steps = try std.fmt.parseInt(usize, instruction[1..], 10),
                    };
            }

            return .{
                .names = names,
                .instructions = instructions,
            };
        }
    };
}

test "solution part 2" {
    try expect(std.mem.eql(u8, solution.part2.expected, solution.part2.actual));
}
test "solution part 1" {
    try expect(std.mem.eql(u8, solution.part1.expected, solution.part1.actual));
}
test "input" {
    _ = input(.Part1);
    _ = input(.Part2);
}
test "parse part 1" {
    const expected_input = Input(.Part1){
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
    for (expected_input.names, input(.Part1).names) |expected, actual| {
        try expect(std.mem.eql(u8, expected, actual));
    }
    for (expected_input.instructions, input(.Part1).instructions) |expected, actual| {
        try expectEqual(expected, actual);
    }
}
