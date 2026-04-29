const std = @import("std");
const uart = @import("uart/uart.zig");
const zigzag = @import("zigzag");
const uart_writer = @import("uart_writer.zig");

// 1. Tell ZigZag the screen size.
// For this UART test, we will hardcode the QEMU size you had earlier.
pub fn getSize() zigzag.Size {
    return .{ .cols = 100, .rows = 40 };
}

// 2. Read bytes from the serial cable into ZigZag's input buffer.
// ZigZag will call this automatically in its event loop to check for keystrokes.
pub fn readInput(buffer: []u8, timeout_ms: i32) usize {
    _ = timeout_ms; // For this simple test, we will just do a non-blocking read.

    // We try to read a single byte from your UART hardware.
    // Assuming '0' means non-blocking in your readByte implementation.
    if (uart.Terminal.readByte(0)) |char| {
        if (buffer.len > 0) {
            buffer[0] = char;
            return 1; // We successfully read 1 byte
        }
    }
    return 0; // No keys were pressed
}

// 3. Expose the UART Writer we built
// This routes ZigZag's screen drawing commands to the serial cable.
pub fn getWriter() std.io.Writer {
    return uart_writer.writer.any();
}
