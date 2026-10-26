const std = @import("std");
const builtin = @import("builtin");

pub fn openCacheDir(
    env_map: *std.process.Environ.Map,
    io: std.Io,
    cache_name: []const u8,
) !std.Io.Dir {
    const home = try openHomeDir(env_map, io);
    defer home.close(io);
    return home.createDirPathOpen(io, cache_name, .{});
}

pub fn openHomeDir(
    env_map: *std.process.Environ.Map,
    io: std.Io,
) !std.Io.Dir {
    const env_var = if (builtin.target.os.tag == .windows)
        "USERPROFILE"
    else
        "HOME";
    const home = env_map.get(env_var) orelse return error.HomeNotFound;
    return std.Io.Dir.openDirAbsolute(io, home, .{});
}
