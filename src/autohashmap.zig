// // // AI Code : May be overkill ; wanted a alternative to csharp dict
const std = @import("std");

fn is_unreserved(b: u8) bool {
    return (b >= '0' and b <= '9') or
        (b >= 'A' and b <= 'Z') or
        (b >= 'a' and b <= 'z') or
        (b == '-') or (b == '.') or (b == '_') or (b == '~');
}

pub const AutoMap = struct {
    map: std.StringHashMap([]const u8),

    allocator: std.mem.Allocator,
    arena: std.heap.ArenaAllocator,

    pub fn init(allocator: std.mem.Allocator) AutoMap {
        var am: AutoMap = undefined;
        am.allocator = allocator;
        am.map = std.StringHashMap([]const u8).init(am.allocator);
        am.arena = std.heap.ArenaAllocator.init(am.allocator);
        return am;
    }

    pub fn deinit(self: *AutoMap) void {
        // free arena allocations
        self.arena.deinit();
        self.map.deinit();
    }

    pub fn add(self: *AutoMap, name: []const u8) !void {
        try self.map.put(name, name);
        const len = name.len;
        if (len == 0) return;
        // check if lowercasing would change the string first
        var differs: bool = false;
        var i: usize = 0;
        while (i < len) : (i += 1) {
            if (std.ascii.toLower(name[i]) != name[i]) {
                differs = true;
                break;
            }
        }
        if (!differs) return;

        const aalloc = self.arena.allocator();
        var lower_buf = try aalloc.alloc(u8, len);
        i = 0;
        while (i < len) : (i += 1) {
            lower_buf[i] = std.ascii.toLower(name[i]);
        }
        // insert slice that points into the arena allocation
        try self.map.put(lower_buf[0..len], name);
    }

    pub fn addWithAliases(self: *AutoMap, name: []const u8, aliases: []const []const u8) !void {
        try self.add(name);
        for (aliases) |a| {
            try self.map.put(a, name);
        }
    }

    pub fn populateFromList(self: *AutoMap, list: []const []const u8) !void {
        for (list) |name| {
            try self.add(name);
        }
    }

    pub fn get(self: *AutoMap, key: []const u8) ?[]const u8 {
        const maybe = self.map.get(key);
        if (maybe == null) return null;
        var s: []const u8 = undefined;
        if (maybe) |found| s = found;
        if (s.len == 0) return s;

        // Unreserved characters per RFC 3986: ALPHA / DIGIT / '-' / '.' / '_' / '~'
        // use top-level `is_unreserved` helper

        // compute needed length (UTF-8 bytes that are not unreserved become %HH)
        var needed: usize = 0;
        var i: usize = 0;
        while (i < s.len) : (i += 1) {
            const b = s[i];
            needed += if (is_unreserved(b)) 1 else 3;
        }

        if (needed == s.len) return s; // nothing to encode

        const a = self.arena.allocator();
        var out = a.alloc(u8, needed) catch return null;
        const hex: [16]u8 = .{ '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F' };
        var oi: usize = 0;
        i = 0;
        while (i < s.len) : (i += 1) {
            const b = s[i];
            if (is_unreserved(b)) {
                out[oi] = b;
                oi += 1;
            } else {
                out[oi] = '%';
                out[oi + 1] = hex[(b >> 4) & 0xF];
                out[oi + 2] = hex[b & 0xF];
                oi += 3;
            }
        }
        return out[0..needed];
    }
};
