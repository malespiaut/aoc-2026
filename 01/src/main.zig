const std = @import("std");
const _01 = @import("_01");

pub fn main(init: std.process.Init) !void {
  const io = init.io;
  const arena: std.mem.Allocator = init.arena.allocator();
  try _01.file_read(io, arena, "input");
}

