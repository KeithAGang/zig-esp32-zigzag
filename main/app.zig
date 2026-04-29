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
    c.vTaskDelay(50);

    const fba = std.heap.FixedBufferAllocator.init(&os_memory_pool);
    _ = fba; // We will pass this to ZigZag's Model-View-Update engine later

    // Tell ZigZag to paint its buffers over our serial cable
    const config = zigzag.terminal.Config{
        //   .output = uart_writer.writer.any(),
    };
    var term = zigzag.Terminal.init(config) catch {
        uart.Terminal.print("Failed to initialize ZigZag!\r\n");
        return;
    };
    // We don't defer term.deinit() because the OS never stops running!
    // 1. Wipe the QEMU screen
    term.clear() catch return;

    // 2. Draw a test UI using the library's absolute positioning
    term.writeAt(2, 5, "╭─────────────────────────────╮") catch return;
    term.writeAt(3, 5, "│  ESP32-C3 BAREMETAL BOOT    │") catch return;
    term.writeAt(4, 5, "│  ZigZag Framework Active    │") catch return;
    term.writeAt(5, 5, "╰─────────────────────────────╯") catch return;

    // 3. Beam the mathematical difference over the UART cable
    term.flush() catch return;

    // Halt the CPU so we can stare at it without melting your i5
    while (true) {
        c.vTaskDelay(100);
    }
}
