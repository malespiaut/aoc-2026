const std = @import("std");

pub fn numbers_get(input: []u8, gpa: std.mem.Allocator) !std.ArrayList(u64) {
    // Tokenize the list of numbers
    var nums = std.mem.tokenizeScalar(u8, std.mem.trim(u8, input, "\r"), '\n');

    // Creating an ArrayList to dynamically store the integer values, because
    // I do not know the size of the array in advance
    var result: std.ArrayList(u64) = .empty;

    while (nums.next()) |token| {
        const val: u64 = try std.fmt.parseInt(u64, token, 10);
        try result.append(gpa, val);
    }

    return result;
}

pub fn main(init: std.process.Init) !void {
    // Read the content of the text file to an allocated array
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "data/day01_input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);

    var values = try numbers_get(input, init.gpa);
    defer values.deinit(init.gpa);
    if (values.items.len < 3) return error.NotEnoughValues;

    // I use a hashmap to count the occurences of a number in the list
    var map: std.array_hash_map.Auto(u64, u64) = .empty;
    defer map.deinit(init.gpa);

    for (values.items) |item| {
        if (map.get(item)) |temp| {
            try map.put(init.gpa, item, temp + 1);
        } else {
            try map.put(init.gpa, item, 1);
        }
    }

    // Find the three most frequent numbers
    const ValuesSortContext = struct {
        values: []const u64,

        pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
            return ctx.values[a_index] < ctx.values[b_index];
        }
    };
    map.sort(ValuesSortContext{ .values = map.values() });

    // Get the 3 most frequent numbers
    const keys = map.keys();
    const start = keys.len -| 3;
    const last_3_keys = keys[start..];

    // Result
    const result = last_3_keys[0] * last_3_keys[1] * last_3_keys[2];

    std.debug.print("The result is {d}\n", .{result});
}
