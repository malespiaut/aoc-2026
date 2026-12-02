const std = @import("std");
//const _01 = @import("_01");

pub fn main(init: std.process.Init) !void {
  // Get the allocator
  var gpa = std.heap.DebugAllocator(.{}){};
  defer _ = gpa.deinit();
  const allocator = gpa.allocator();

  // Read the content of the text file to an allocated array
  const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "data/day01_input.txt", init.gpa, .unlimited);
  defer init.gpa.free(input);

  // Tokenize the list of numbers
  var nums = std.mem.tokenizeAny(u8, input, "\n");

  // Creating an ArrayList to dynamically store the interger values, because
  // I do not know the size of the array in advance
  var nums_value: std.ArrayList(u64) = .empty;
  defer nums_value.deinit(allocator);

  while (nums.next()) |token|
  {
    const val: u64 = try std.fmt.parseInt(u64, token, 10);
    try nums_value.append(allocator, val);
  }

  // I use a haskmap to count the occurences of a number in the list
  var map: std.array_hash_map.Auto(u64, u64) = .empty;
  defer map.deinit(allocator);

  for (nums_value.items) |item|
  {
    if (map.get(item)) |temp|
    {
      try map.put(allocator, item, temp + 1);
    }
    else
    {
      try map.put(allocator, item, 1);
    }
  }

  // Find the three most frequent numbers
  const ValuesSortContext = struct {
    values: []const u64,

    pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
      return ctx.values[a_index] < ctx.values[b_index];
    }
  };
  map.sort(ValuesSortContext{.values = map.values()});

  // Print on screen
  //var it = map.iterator();
  //while (it.next()) |entry|
  //{
  //  std.debug.print("{},{}\n", .{ entry.key_ptr.*, entry.value_ptr.*});
  //}

  // Get the 3 most frequent numbers
  const keys = map.keys();
  const start = keys.len -| 3;
  const last_3_keys = keys[start..];

  //for (last_3_keys) |k| {
  //  std.debug.print("{d}\n", .{k});
  //}

  // Result
  const result = last_3_keys[0] * last_3_keys[1] * last_3_keys[2];

  std.debug.print("The result is {d}\n", .{result});
}
