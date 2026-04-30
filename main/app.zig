const std = @import("std");
const uart = @import("uart/uart.zig");
const zigzag = @import("zigzag");

// In app.zig (Only works on 'freestanding' targets)
pub const os = struct {
    pub const system = struct {
        pub fn write(fd: i32, buf: [*]const u8, count: usize) usize {
            if (fd == 1) { // File Descriptor 1 is Standard Output (stdout)
                uart.Terminal.print(buf[0..count]);
                return count;
            }
            // If ZigZag tries to write to stderr (fd 2) or anything else, just pretend it worked.
            return count;
        }
    };
};

// 1. 🔥 THE LOGGER INTERCEPT 🔥
// This overrides the default Zig logger for the entire application and all dependencies.
pub fn log(
    comptime level: std.log.Level,
    comptime scope: @TypeOf(.EnumLiteral),
    comptime format: []const u8,
    args: anytype,
) void {
    _ = level;
    _ = scope;

    // We format the string into a temporary buffer...
    var buf: [512]u8 = undefined;
    const msg = std.fmt.bufPrint(&buf, format, args) catch return;

    // ...and blast it out the UART!
    uart.Terminal.print(msg);
}

// Ensure the standard library uses our custom logger
pub const std_options: std.Options = .{
    .log_level = .debug,
    .logFn = log,

    .page_size_min = 4096,
    .page_size_max = 4096,
};

var os_memory_pool: [32768]u8 = undefined;

export fn app_main() void {
    const c = @import("idf_c/idf_c.zig").c;
    uart.Terminal.init();

    c.vTaskDelay(100);
    uart.Terminal.print("\r\n\r\n================================\r\n");
    uart.Terminal.print(">>> RAW UART IS ALIVE! <<<\r\n");
    uart.Terminal.print("================================\r\n\r\n");

    const fba = std.heap.FixedBufferAllocator.init(&os_memory_pool);
    _ = fba;

    // 2. We use standard logging instead of trying to wire up a fake file!
    std.log.info("Starting ZigZag Init...", .{});

    const config = zigzag.terminal.Config{
        .alt_screen = false,
        .mouse = false,
        .hide_cursor = false,
    };

    var term = zigzag.Terminal.init(config) catch {
        std.log.err("Failed to init ZigZag!", .{});
        return;
    };

    term.clear() catch {};

    // 3. Draw the UI
    term.writeAt(2, 5, "╭─────────────────────────────╮") catch {};
    term.writeAt(3, 5, "│  ESP32-C3 BAREMETAL BOOT    │") catch {};
    term.writeAt(4, 5, "│  ZigZag Framework Active    │") catch {};
    term.writeAt(5, 5, "╰─────────────────────────────╯") catch {};

    term.writeAt(6, 0, "\r\n\r\n") catch {};

    term.flush() catch {};

    while (true) {
        c.vTaskDelay(100);
    }
}
