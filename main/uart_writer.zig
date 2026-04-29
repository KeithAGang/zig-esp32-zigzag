const std = @import("std");
const uart = @import("uart/uart.zig"); // Adjust this path if your uart.zig is elsewhere

// A dummy context since our UART driver uses global/static state
const UartContext = void;
pub const UartError = error{};

// We create a standard Zig Writer type
pub const Writer = std.io.Writer(UartContext, UartError, writeBytes);

// This is the function Zig's standard library will call whenever
// ZigZag says "flush the screen"
fn writeBytes(_: UartContext, bytes: []const u8) UartError!usize {
    // Send the raw ANSI bytes directly to your existing hardware driver
    uart.Terminal.print(bytes);
    return bytes.len;
}

// We instantiate a global instance of this writer for platform_config.zig to use
pub const writer: Writer = .{ .context = {} };
