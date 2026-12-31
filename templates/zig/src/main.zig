const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    // the arena lives as long as the process, fine for args
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const name = if (args.len > 1) args[1] else "world";

    var buffer: [1024]u8 = undefined;
    var stdout_writer: Io.File.Writer = .init(.stdout(), init.io, &buffer);
    const stdout = &stdout_writer.interface;

    try greet(stdout, name);
    try stdout.flush();
}

pub fn greet(writer: *Io.Writer, name: []const u8) Io.Writer.Error!void {
    try writer.print("hello, {s}!\n", .{name});
}

test greet {
    var buffer: [64]u8 = undefined;
    var writer: Io.Writer = .fixed(&buffer);

    try greet(&writer, "ziggy");
    try std.testing.expectEqualStrings("hello, ziggy!\n", writer.buffered());
}
