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

pub fn occurences_hashmap_get(values: std.array_list.Aligned(u64, null), gpa: std.mem.Allocator) !std.AutoArrayHashMapUnmanaged(u64, u64) {
    // I use a hashmap to count the occurences of a number in the list
    var map: std.array_hash_map.Auto(u64, u64) = .empty;

    for (values.items) |item| {
        const entry = try map.getOrPutValue(gpa, item, 0);
        entry.value_ptr.* += 1;
    }

    return map;
}

pub fn hashmap_top3_get(map: *std.AutoArrayHashMapUnmanaged(u64, u64)) ![]u64 {
    // Find the three most frequent numbers
    const ValuesSortContext = struct {
        values: []const u64,

        pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
            return ctx.values[a_index] < ctx.values[b_index];
        }
    };
    map.*.sort(ValuesSortContext{ .values = map.*.values() });

    // Get the 3 most frequent numbers
    const keys = map.*.keys();
    const start = keys.len -| 3;

    return keys[start..];
}

pub fn main(init: std.process.Init) !void {
    // Read the content of the text file to an allocated array
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "data/day01_input.txt", init.gpa, .unlimited);
    defer init.gpa.free(input);

    var values = try numbers_get(input, init.gpa);
    defer values.deinit(init.gpa);
    if (values.items.len < 3) return error.NotEnoughValues;

    var map = try occurences_hashmap_get(values, init.gpa);
    defer map.deinit(init.gpa);

    const last_3_keys = try hashmap_top3_get(&map);

    // Result
    const result = last_3_keys[0] * last_3_keys[1] * last_3_keys[2];

    std.debug.print("The result is {d}\n", .{result});
}
