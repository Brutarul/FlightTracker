const std = @import("std");

pub fn main() !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    defer _ = gpa.deinit();

    var client: std.http.Client = .{
        .allocator = gpa.allocator(),
    };
    defer client.deinit();

    var result_body = std.Io.Writer.Allocating.init(gpa.allocator());
    defer result_body.deinit();

    const response = try client.fetch(.{
        .location = .{ .url = "https://www.simbrief.com/api/xml.fetcher.php?userid=783270" },
        .response_writer = &result_body.writer,
    });

    if (response.status.class() == .success) {
        std.debug.print("{s}", .{result_body.written()});
    } else {
        std.debug.print("request failed: {?s}", .{response.status.phrase()});
    }
}
