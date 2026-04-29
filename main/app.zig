const std = @import("std");
const uart = @import("uart/uart.zig");
const zigzag = @import("zigzag");
const uart_writer = @import("uart_writer.zig");

// 🔥 THE DEPENDENCY INJECTION SOCKET 🔥
// This proves to ZigZag that it is running on your hardware
pub const zigzag_options = @import("platform_config.zig");

// We keep your safe static RAM for future ZigZag allocations!
var os_memory_pool: [32768]u8 = undefined;

export fn app_main() void {
    const c = @import("idf_c/idf_c.zig").c;
    uart.Terminal.init();
    // Delay slightly to let the serial monitor connect
    c.vTaskDelay(100);
    uart.Terminal.print("\r\n\r\n================================\r\n");
    uart.Terminal.print(">>> RAW UART IS ALIVE! <<<\r\n");
    uart.Terminal.print("================================\r\n\r\n");

    const fba = std.heap.FixedBufferAllocator.init(&os_memory_pool);
    _ = fba; // We will pass this to ZigZag's Model-View-Update engine later

    // Tell ZigZag to paint its buffers over our serial cable
    // 1. 🔥 DISABLE the VT100 hijackers so it prints like normal text!
    const config = zigzag.terminal.Config{
        .alt_screen = false,
        .mouse = false,
        .hide_cursor = false,
    };

    var term = zigzag.Terminal.init(config) catch {
        uart.Terminal.print("Failed to init ZigZag!\r\n");
        return;
    };

    term.clear() catch {};

    // 2. Draw the UI
    term.writeAt(2, 5, "╭─────────────────────────────╮") catch {};
    term.writeAt(3, 5, "│  ESP32-C3 BAREMETAL BOOT    │") catch {};
    term.writeAt(4, 5, "│  ZigZag Framework Active    │") catch {};
    term.writeAt(5, 5, "╰─────────────────────────────╯") catch {};

    // 3. 🔥 THE HARDWARE FLUSH: Force a newline to trigger the ESP32 UART FIFO
    term.writeAt(6, 0, "\r\n\r\n") catch {};

    term.flush() catch {};

    while (true) {
        c.vTaskDelay(100);
    }
}
