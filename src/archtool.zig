const std = @import("std");
const log = std.log.scoped(.gig);

pub fn extractTemplate(
    root: std.Io.Dir,
    archive_name: []const u8,
    output_name: []const u8,
    key: []const u8,
    arena: std.mem.Allocator,
    io: std.Io,
) !void {
    const archive = try root.openFile(io, archive_name, .{});
    defer archive.close(io);
    var archive_buf: [4096]u8 = undefined;
    var archive_reader = archive.reader(io, &archive_buf);
    var window: [std.compress.flate.max_window_len]u8 = undefined;
    var gzip = std.compress.flate.Decompress.init(
        &archive_reader.interface,
        .gzip,
        &window,
    );
    var name_buf: [std.fs.max_path_bytes]u8 = undefined;
    var link_buf: [std.fs.max_path_bytes]u8 = undefined;
    var entries = std.tar.Iterator.init(
        &gzip.reader,
        .{ .file_name_buffer = &name_buf, .link_name_buffer = &link_buf },
    );
    const wanted = try std.fmt.allocPrint(
        arena,
        "gitignore-master/{s}.gitignore",
        .{key},
    );
    while (try entries.next()) |entry| {
        if (entry.kind != .file or !std.mem.eql(u8, entry.name, wanted))
            continue;
        var contents = std.Io.Writer.Allocating.init(arena);
        defer contents.deinit();
        try entries.streamRemaining(entry, &contents.writer);
        const output = try std.Io.Dir.cwd()
            .createFile(io, output_name, .{});
        defer output.close(io);
        try output.writeStreamingAll(io, contents.written());
        log.info("Wrote {s} from {s}\n", .{ output_name, entry.name });
        return;
    }
    log.info("No template found for {s}\n", .{key});
    return error.GitignoreNotFound;
}
