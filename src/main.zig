const std = @import("std");
const http = std.http;
const builtin = @import("builtin");

const config = @import("config");

const ah = @import("autohashmap.zig");
const fstool = @import("fstool.zig");
const nettool = @import("reqtool.zig");
const archtool = @import("archtool.zig");

const log = std.log.scoped(.gig);
const cache_name = ".gig";
const archive_name = "gitignore.tar.gz";
const archive_url = "https://github.com/Shorotshishir/gitignore/archive/refs/heads/master.tar.gz";
const output_name = ".gitignore";

const help_text =
\\
\\Usage: gig [OPTION]
\\
\\Options:
\\  -h, --help      show this message
\\  -v, --version   show app version
\\  -s, --sync      sync local gig cache to latest; if no local , downloads
\\  -c, --clean     clean gig cache dir
\\  <language-name> create gitignore file for that language
\\
\\Example:
\\  gig zig         creates gitignore for zig project
;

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
    const home = try fstool.openHomeDir(env_map, io);
    defer home.close(io);

    home.deleteTree(io, cache_name)
        catch |err| switch (err) {
            error.FileBusy => {},
            else => return err,
        };
    log.info("cleaned : {s}\n", .{cache_name});
}

fn doSync(
    env_map: *std.process.Environ.Map,
    arena: std.mem.Allocator,
    io: std.Io,
) !void {
    const cache = try fstool.openCacheDir(env_map, io, cache_name);
    defer cache.close(io);

    try ensureArchive(cache, arena, io);
}

fn showHelp() void {
    log.info("{s}\n", .{help_text});
}

fn getGitignoreFromArchive(
    key: []const u8,
    env_map: *std.process.Environ.Map,
    arena: std.mem.Allocator,
    io: std.Io,
) !void {
    const root = try fstool.openCacheDir(env_map, io, cache_name);
    defer root.close(io);
    try ensureArchive(root, arena, io);
    try archtool.extractTemplate(
        root,
        archive_name,
        output_name,
        key,
        arena,
        io,
    );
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
    try nettool.download(arena, io, archive_url, &response_body);
    const file = try root.createFile(io, archive_name, .{});
    defer file.close(io);
    try file.writeStreamingAll(io, response_body.written());
    log.info("Downloading anew!!!\n", .{});
}
