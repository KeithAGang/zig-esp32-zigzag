const std = @import("std");
const uart = @import("uart/uart.zig"); // Adjust this path if your uart.zig is elsewhere

pub const Writer = struct {
    pub fn write(self: @This(), bytes: []const u8) !usize {
        _ = self;
        uart.Terminal.print(bytes); // Blast it to the serial cable
        return bytes.len;
    }

    pub fn writeAll(self: @This(), bytes: []const u8) !void {
        _ = self;
        uart.Terminal.print(bytes); // Blast it to the serial cable
    }
};

pub const writer: Writer = .{};
