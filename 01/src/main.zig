const std = @import("std");
const _01 = @import("_01");

pub fn main(init: std.process.Init) !void {
  const io = init.io;
  const arena: std.mem.Allocator = init.arena.allocator();
  const file_content: []const u8 = try _01.file_read(io, arena, "input");

  const num_array_len: usize = _01.newlines_count(file_content);
  const num_array = try arena.alloc(i32, num_array_len);

  @memset(num_array, 0);

  var i: usize = 0;
  for (file_content) |fc|
  {
    if (std.ascii.isDigit(fc))
    {
      num_array[i] *= 10;
      num_array[i] += fc - '0';
    }
    else
    {
      std.debug.print("{}\n", . { num_array[i] });
      i += 1;
    }
  }

}

