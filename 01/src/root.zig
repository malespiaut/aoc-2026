//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

/// Reading a file using a std.Io interface, with a std.mem.Allocator interface
/// This reads the entire contents of the file into memory.
pub fn file_read(io: std.Io, allocator: std.mem.Allocator, filename: []const u8) ![]const u8
{
  const cwd = std.Io.Dir.cwd();
  const file = try cwd.openFile(io, filename, .{ .mode = .read_only });
  defer file.close(io);

  const filesize = try file.length(io);
  std.debug.print("file length: {any}\n", .{ filesize});

  const buffer = try allocator.alloc(u8, 4096);
  defer allocator.free(buffer);

  var fr = file.reader(io, buffer);

  const fr_buffer = try allocator.alloc(u8, filesize);
  //defer allocator.free(fr_buffer);
  fr.interface.readSliceAll(fr_buffer) catch |err| {
    std.log.err("read failed: {}", .{ err });
  };
  return fr_buffer;
  //std.debug.print("{s}\n", .{fr_buffer});
}

pub fn newlines_count(stream: []const u8) usize
{
  var result: usize = 0;
  for (stream) |c| {
    if (std.ascii.isDigit(c)) {
      result += 1;
    }
  }
  return result;
}

test "testing file_read()" {
  const io: std.Io = std.testing.io;
  const allocator: std.mem.Allocator = std.testing.allocator;
  try file_read(io, allocator, "some.txt");
}

//pub fn printAnotherMessage(writer: *Io.Writer) Io.Writer.Error!void {
//    try writer.print("Run `zig build test` to run the tests.\n", .{});
//}

//pub fn add(a: i32, b: i32) i32 {
//    return a + b;
//}

//test "basic add functionality" {
//   try std.testing.expect(add(3, 7) == 10);
//}
