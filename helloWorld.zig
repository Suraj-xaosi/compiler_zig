const std = @import("std");

pub fn main() void {
    std.debug.print("Hello, World!\n", .{});
    writemyname();
}

fn writemyname() void {
    std.debug.print("suraj\n", .{});
}
