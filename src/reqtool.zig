const std = @import("std");
const http = std.http;
const log = std.log.scoped(.gig);

pub fn download(
    arena: std.mem.Allocator,
    io: std.Io,
    url: []const u8,
    response_body: *std.Io.Writer.Allocating,
) !void {
    var client = http.Client{ .allocator = arena, .io = io };
    defer client.deinit();
    const response = try client.fetch(
        .{
            .method = .GET,
            .location = .{ .uri = try std.Uri.parse(url) },
            .response_writer = &response_body.writer,
            .headers = .{ .accept_encoding = .{ .override = "identity" } },
            .keep_alive = false,
        },
    );
    if (response.status != .ok) {
        log.err("HTTP error status: {}\n", .{response.status});
        return error.DownloadFailed;
    }
}
