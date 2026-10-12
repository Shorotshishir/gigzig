const std = @import("std");
const http = std.http;
const log = std.log.scoped(.gig);
const builtin = @import("builtin");
const config = @import("config");

const ah = @import("autohashmap.zig");
const cache_name = ".gig";
const archive_name = "gitignore.tar.gz";
const archive_url = "https://github.com/Shorotshishir/gitignore/archive/refs/heads/master.tar.gz";
const output_name = ".gitignore";

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    if (args.len < 2) {
        showHelp();
        return;
    }

    if (
        std.mem.eql(u8, args[1], "--help")
            or std.mem.eql(u8, args[1], "-h")
    ) {
        showHelp();
        return;
    }

    if (
        std.mem.eql(u8, args[1], "--clean")
            or std.mem.eql(u8, args[1], "-c")
    ) {
        try doCleanup(init.environ_map, init.io);
        return;
    }

    if (
        std.mem.eql(u8, args[1], "--sync")
            or std.mem.eql(u8, args[1], "-s")
    ) {
        try doSync(init.environ_map, arena, init.io);
        return;
    }

    if (
        std.mem.eql(u8, args[1], "--version")
            or std.mem.eql(u8, args[1], "-v")
    ) {
        try showVersion();
        return;
    }

    var automap = try ah.createLanguageMap(arena);
    defer automap.deinit();

    if (automap.get(args[1])) |key| {
        log.info("Getting {s} gitignore...\n", .{key});
        try getGitignoreFromArchive(key, init.environ_map, arena, init.io);
    } else {
        log.info("Language {s} not found\n", .{args[1]});
    }
}

fn showVersion() !void {
    log.info("gig {s}\n", .{config.version});
}

fn doCleanup(env_map: *std.process.Environ.Map, io: std.Io) !void {
    const home = try openHomeDir(env_map, io);
    defer home.close(io);

    home.deleteTree(io, cache_name)
        catch |err| switch (err) {
            error.FileBusy => {},
            else => return err,
        };
    log.info("cleaned : {s}\n", .{cache_name});
}

fn openHomeDir(env_map: *std.process.Environ.Map, io: std.Io) !std.Io.Dir {
    const env_var = if (builtin.target.os.tag == .windows)
        "USERPROFILE"
    else
        "HOME";
    const home = env_map.get(env_var) orelse return error.HomeNotFound;
    return std.Io.Dir.openDirAbsolute(io, home, .{});
}

fn doSync(
    env_map: *std.process.Environ.Map,
    arena: std.mem.Allocator,
    io: std.Io,
) !void {
    const cache = try openCacheDir(env_map, io);
    defer cache.close(io);

    try ensureArchive(cache, arena, io);
}

fn showHelp() void {
    log.info("Showing Help\n", .{});
}

fn getGitignoreFromArchive(
    key: []const u8,
    env_map: *std.process.Environ.Map,
    arena: std.mem.Allocator,
    io: std.Io,
) !void {
    const root = try openCacheDir(env_map, io);
    defer root.close(io);
    try ensureArchive(root, arena, io);
    try extractTemplate(root, key, arena, io);
}

fn openCacheDir(
    env_map: *std.process.Environ.Map,
    io: std.Io,
) !std.Io.Dir {
    const home = try openHomeDir(env_map, io);
    defer home.close(io);
    return home.createDirPathOpen(io, cache_name, .{});
}

fn ensureArchive(
    root: std.Io.Dir,
    arena: std.mem.Allocator,
    io: std.Io,
) !void {
    const cached = root.openFile(io, archive_name, .{})
        catch |err| switch (err) {
            error.FileNotFound => null,
            else => return err,
        };
    if (cached) |archive| {
        defer archive.close(io);
        if ((try archive.stat(io)).size > 0) return;
    }

    var response_body = std.Io.Writer.Allocating.init(arena);
    defer response_body.deinit();
    var client = http.Client{ .allocator = arena, .io = io };
    defer client.deinit();
    const response = try client.fetch(
        .{
            .method = .GET,
            .location = .{ .uri = try std.Uri.parse(archive_url) },
            .response_writer = &response_body.writer,
            .headers = .{ .accept_encoding = .{ .override = "identity" } },
            .keep_alive = false,
        },
    );
    if (response.status != .ok) {
        log.err("HTTP error status: {}\n", .{response.status});
        return error.DownloadFailed;
    }
    const file = try root.createFile(io, archive_name, .{});
    defer file.close(io);
    try file.writeStreamingAll(io, response_body.written());
    log.info("Downloading anew!!!\n", .{});
}

fn extractTemplate(
    root: std.Io.Dir,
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
